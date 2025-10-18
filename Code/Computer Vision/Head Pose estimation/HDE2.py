import threading
import cv2
import mediapipe as mp
import numpy as np
import time
import redis

#global variables
current_x,current_y = None,None
Streaming = False
terminate_event = threading.Event()  # Event to signal termination
display_lock = threading.Lock()  # Lock for cv2.imshow
frame = None   # latest Frame to be displayed
client = None   
someExceptionOccured = False

def coordinate_binning(x,y):
    #correction of the values of x and y
    if y > 90:
        y = 90
    elif y < -90:
        y = -90
    else:
        y = round(y / 15) * 15

    if x > 45:
        x = 45
    elif x < -45:
        x = -45
    else:
        x = round(x / 15) * 15

    return x,y

def scaling(x,y):
    if y<0:
        y=y*5.62
    else:
        y=y*10.58

    if x<0:
        x=x*3.46
    else:
        x=x*3.75

    # if y<0:
    #     y=y*3.6
    # else:
    #     y=y*10

    # if x<0:
    #     x=x*7
    # else:
    #     x=x*4.5

    return x,y

#takes the current values of x and y and returns them
def get_current_values(): 
    global current_x, current_y
    return current_x, current_y

def initialize():
    #redis client initialization
    global client,someExceptionOccured
    
    #cloud initialisation

    # client = redis.Redis(host='redis-12001.c11.us-east-1-2.ec2.cloud.redislabs.com', port=12001,password='lB39si6mIcajey7uKpxuvXr1bFS6iQ8x')
    # print("redis client Ping:", client.ping())

    try: 
        client = redis.Redis(host='localhost', port=6379,username='default',password="soundscape")
        print("redis client Ping:", client.ping())
    
    except Exception as e:
        print("Redis connection error: ", e)
        someExceptionOccured = True
        client = None
        return None, None
    
    #mediapipe initialization
    mp_face_mesh = mp.solutions.face_mesh
    # Faces with detection confidence scores below this threshold will not be considered for further processing.
    # Tracking confidence determines the minimum confidence score required for the face mesh model to continue tracking the landmarks of a detected face across multiple frames.
    # only one face is tracked with full commitment. although if any noise occurs while tracking this face, other face will be caught and held onto. 
    face_mesh = mp_face_mesh.FaceMesh(min_detection_confidence=0.9, min_tracking_confidence=0.9)
    
    #camera initialization
    try:
        cap = cv2.VideoCapture(1)
    except Exception as e:
        client.xadd('error_log', {'error': 'Camera connection error', 'camera':"Logitech1" , 'exception': str(e),'status': 'inactive'})
        print("Camera connection error: ", e)
        someExceptionOccured = True
        cap = None
        return None, None
    
    client.xadd('HPE2Status', {'hpe2_active': 'online'}, id='*',maxlen=1, approximate=False, nomkstream=False)
    return face_mesh, cap

def detect_face(face_mesh,image):
    # Flip the image horizontally for a later selfie-view display
    # Also convert the color space from BGR to RGB
    image = cv2.cvtColor(cv2.flip(image, 1), cv2.COLOR_BGR2RGB)
    # To improve performance
    image.flags.writeable = False
    # Get the result 
    results = face_mesh.process(image)
    # To improve performance
    image.flags.writeable = True
    # Convert the color space from RGB to BGR
    image = cv2.cvtColor(image, cv2.COLOR_RGB2BGR)
    return results, image

def estimate_head_pose(image, results):
    img_h, img_w, img_c = image.shape
    face_3d = []
    face_2d = []
    if results.multi_face_landmarks:
        for face_landmarks in results.multi_face_landmarks:
            for idx, lm in enumerate(face_landmarks.landmark):
                if idx == 33 or idx == 263 or idx == 1 or idx == 61 or idx ==291 or idx==199:
                    if idx == 1:
                        nose_2d = (lm.x * img_w, lm.y * img_h)
                        nose_3d = (lm.x * img_w, lm.y * img_h, lm.z*img_w)

                    x, y = int(lm.x * img_w), int(lm.y * img_h)
                    # Get the 2D Coordinates
                    face_2d.append([x, y])
                    # Get the 3D Coordinates
                    
                    face_3d.append([x, y, lm.z])
            # Convert it to the NumPy array
            face_2d = np.array(face_2d, dtype=np.float64)
            # Convert it to the NumPy array
            face_3d = np.array(face_3d, dtype=np.float64)
            # The camera matrix
            camera_focal_length = 4
            sensorWidth = 3.58
            focal_length = (camera_focal_length*img_w)/sensorWidth  #focal length in pixels
        
            cam_matrix = np.array([ [focal_length, 0, img_h/ 2], [0, focal_length, img_w/ 2], [0, 0, 1]])
            # The Distance Matrix
            dist_matrix = np.zeros((4, 1), dtype=np.float64)
            
            # Solve PnP
            # This function solves the Perspective-n-Point (PnP) problem, which is a method to estimate the pose (position and orientation) of an object relative to a camera using its 3D coordinates in the object's frame (face_3d) and their corresponding 2D projections in the image (face_2d).
            # It returns the rotation and translation vectors (rot_vec and trans_vec) that describe the pose of the object in the camera coordinate system.
            success, rot_vec, trans_vec = cv2.solvePnP(face_3d, face_2d, cam_matrix, dist_matrix)
            
            # Get rotational 
            # This function converts a rotation vector (rot_vec) to a rotation matrix (rmat). The rotation matrix describes the orientation of the object in 3D space.
            rmat, jac = cv2.Rodrigues(rot_vec)
            
            # Get angles: Euler angles
            # cv2.RQDecomp3x3: This function decomposes a 3x3 rotation matrix (rmat) into three rotations around the x, y, and z axes. It returns the Euler angles (angles) representing these rotations. In this context, these Euler angles can be interpreted as the pitch, yaw, and roll angles of the head pose.
            # Euler angles provide a straightforward way to interpret the orientation of an object in terms of rotations around its principal axes (pitch, yaw, and roll). This makes it easier to understand and communicate the orientation of the head.
            angles, mtxR, mtxQ, Qx, Qy, Qz = cv2.RQDecomp3x3(rmat)
            
            #correction for the values of x and y (depending on camera position)
            shift_x = 1
            shift_y = 2
            
            # Get the y rotation degree
            x = (angles[0]*360)-shift_x
            y = (angles[1]*360)-shift_y

            #scaling required for the values of x and y
            x,y = scaling(x,y)

            #binning of the values of x and y
            x_binned,y_binned = coordinate_binning(x,y)
            # x_binned,y_binned = x,y

            #display
            image=visualise(image, x,y,x_binned,y_binned, nose_2d, nose_3d, rot_vec, trans_vec, cam_matrix, dist_matrix)
            
            return x_binned, -y_binned, image   #negative as the y convention is opposite
        
    return None, None, image

def visualise(image, x,y,x_binned,y_binned,nose_2d, nose_3d, rot_vec, trans_vec, cam_matrix, dist_matrix):
    nose_3d_projection, jacobian = cv2.projectPoints(nose_3d, rot_vec, trans_vec, cam_matrix, dist_matrix)
    p1 = (int(nose_2d[0]), int (nose_2d[1]))
    p2 = (int(nose_2d[0] + y * 1), int (nose_2d[1] - x * 1))
    cv2.line(image, p1, p2, (255, 0, 0), 3)
    
    # Add the text on the image
    cv2.putText(image, "Program for Head Pose Estimation", (20, 50), cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 255, 0), 3)
    cv2.putText(image, "Elevation: " + str(int(x)), (0, 150), cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 0, 255), 3)
    cv2.putText(image, "Azimuth: " + str(int(-y)), (0, 200), cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 0, 255), 3)
    cv2.putText(image, "Binned Elevation: " + str(int(x_binned)), (600, 150), cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 0, 255), 3)
    cv2.putText(image, "Binned Azimuth: " + str(int(-y_binned)), (600, 200), cv2.FONT_HERSHEY_SIMPLEX, 2, (0, 0, 255), 3)
    
    return image

def video_processing():
    global current_x, current_y,frame
    face_mesh, cap=initialize()
    while cap is not None and cap.isOpened() and not terminate_event.is_set():
        success, image = cap.read()
        results, image= detect_face(face_mesh, image)
        x,y,image=estimate_head_pose(image, results)
        #print("x: ", x, "y: ", y)
        if x is not None and y is not None:
            current_x = int(x);current_y = int(y)
        else:
            current_x = None;current_y = None
        
        if image is not None: 
            frame = image.copy()  # Store the latest frame to be displayed
        
    print("Video processing terminated")
    if cap is not None:
        cap.release()
    cv2.destroyAllWindows()

def stream_values():
    time.sleep(2)
    global Streaming
    Streaming = True
    main_stream_name = "video_stream"
    private_stream_name = "stream2"
    relative_time = 0
        
    #if stream exists, delete stream
    if client.exists(main_stream_name):
        client.delete(main_stream_name)

    print("Started Stream")
    start_time = time.time()  # Get the start time of the stream
    # prev = None
    while Streaming and not terminate_event.is_set() and client is not None:
        x, y = get_current_values()
        if x is not None and y is not None:
            #print("Elevation: ", x, "Azimuth: ", y)
            data = {'Camera':'Logitech2','Elevation': x, 'Azimuth': y, 'relative_time': relative_time}
            current_time = time.time()
            relative_time = int(current_time - start_time)
            # if prev is not None:
            #     if prev['Elevation'] == x and prev['Azimuth'] == y:
            #         continue
            # prev = data
            print("Elevation: ", x, "Azimuth: ", y, "Relative Time: ", relative_time)
            client.xadd(main_stream_name, data, maxlen=10, approximate=False, nomkstream=False)
            client.xadd(private_stream_name, data, maxlen=1, approximate=False, nomkstream=False)
            client.expire(private_stream_name, 1)
        time.sleep(1)

    print("Streaming terminated")

#------------------------Main thread--------------------------------------

# Start streaming in a separate thread
streaming_thread = threading.Thread(target=stream_values)
streaming_thread.start()

# Start video processing in the second thread
video_processing_thread = threading.Thread(target=video_processing)
video_processing_thread.start()

while not terminate_event.is_set():
    if frame is not None:
        cv2.imshow('Head Pose Estimation', frame)
    if cv2.waitKey(1) & 0xFF == 27 or someExceptionOccured:
        break

Streaming = False
terminate_event.set()

client.xadd('HPE2Status', {'hpe2_active': 'offline'}, id='*',maxlen=1, approximate=False, nomkstream=False)

# Wait for threads to finish
video_processing_thread.join()
streaming_thread.join()


