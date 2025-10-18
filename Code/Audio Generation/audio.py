import glob
import os
import shutil
from fastapi.responses import StreamingResponse
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np
import re
from fastapi import Body, FastAPI, Query
from pydantic import BaseModel
import soundfile as sf  #read audio
import librosa  #resample function
from scipy import signal   #fast convolution function
import uvicorn
import pyroomacoustics as pra
from difflib import SequenceMatcher
import os
from fastapi.middleware.cors import CORSMiddleware
from redis import Redis
import warnings
import signal as sig 
import json
warnings.filterwarnings('ignore', message='.*PySoundFile failed. Trying audioread instead.*')
warnings.filterwarnings('ignore', category=FutureWarning, message='.*__audioread_load.*')


import firebase_admin
import google.cloud
from firebase_admin import credentials, firestore

app = FastAPI()

# ip = '192.168.68.123'  #static
ip = None

#middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

def cleanup_before_exit():
    redis.xadd("AudioServerStatus", {"as_active": "offline"}, id='*', maxlen=1, approximate=False)

def sigint_handler(sig, frame):
    cleanup_before_exit()
    # Raise KeyboardInterrupt again to exit the application
    raise KeyboardInterrupt

sig.signal(sig.SIGINT, sigint_handler)

#all global vars
redis = None
source1_filename = None
source2_filename = None
source1_filepath = None
source2_filepath = None
source1 = None
source2 = None
head_pose = None
human_location = None
dataset_number = None
room_var = None
no_of_tracks_generated = 0


def firebase_init():
    global ip
    cred = credentials.Certificate("bhargavabhatkurse-firebase-adminsdk-1jxxk-a60e8d8366.json")
    app = firebase_admin.initialize_app(cred)

    store = firestore.client()
    doc_ref = store.collection(u'IP').limit(1)

    try:
        docs = doc_ref.get()
        for doc in docs:
            print(u'Firestore:{}'.format(doc.to_dict()))
            ip = doc.to_dict()['ip']
    except google.cloud.exceptions.NotFound:
        print(u'Missing data')

def redis_init():
    global redis,ip
    redis = Redis(host=ip, port=6379,password='soundscape',decode_responses=True)
    #redis = Redis(host='localhost', port=6379,decode_responses=True)
    print("Redis status: ",redis.ping())
#initialise the file structure
# Delete files starting with "room_" if they exist in the current directory
def directory_init():
    #clear the processed audio directory
    def clear_directory(directory):
        processed_files = [f for f in os.listdir(directory)]
        for file in processed_files:
            #print("Removing file:", file)
            os.remove(directory+"/"+file)
        
    clear_directory("visuals")
    clear_directory("processed_audio/final")
    clear_directory("processed_audio/intermediate")
    clear_directory("raw_audio")

    print("Directory cleared")

def sound_normalisation():
    # Directory containing audio files to normalize
    directory = 'true_raw_audio'
    # List to store amplitudes of all audio files
    amplitudes = []
    common_sr = 48000

    # Iterate over all files in the directory
    for filename in os.listdir(directory):
        if filename.endswith('.wav'):
            # Load audio file
            audio, sr = librosa.load(os.path.join(directory, filename), sr=common_sr)
            
            # Calculate root mean square (RMS) amplitude
            rms_amplitude = librosa.feature.rms(y=audio)
            amplitude = rms_amplitude.mean()
            
            # Store amplitude of the audio file
            amplitudes.append(amplitude)

    # Calculate the average amplitude
    average_amplitude = sum(amplitudes) / len(amplitudes)

    # Iterate over all files in the directory again to normalize
    for filename in os.listdir(directory):
        if filename.endswith('.wav'):
            # Load audio file
            audio, sr = librosa.load(os.path.join(directory, filename), sr=common_sr)
            
            # Normalize audio to the average amplitude
            normalized_audio = audio * (average_amplitude / amplitude)
            
            # Export normalized audio back to the same file
            sf.write(os.path.join("raw_audio", filename), normalized_audio, sr)
    print("Audio files normalized")

def copy_files():
    # Copy all files from the "true_raw_audio" directory to the "raw_audio" directory
    for filename in os.listdir('true_raw_audio'):
        if filename.endswith('.wav'):
            shutil.copy(os.path.join('true_raw_audio', filename), 'raw_audio')
    print("Files copied")
class datasetCharacteristic(BaseModel):
    sex: str
    hairstyle: str
    description: str = None

class roomSetup(BaseModel):
    width: float = 10
    length: float = 10 
    
    ceiling: str = "concrete_floor"
    floor: str = "concrete_floor"
    east: str = "concrete_floor"
    west: str = "concrete_floor"
    north: str = "concrete_floor"
    south: str = "concrete_floor"

    reflection_order: int = 3

    isabsorption: bool = True
    israytracing: bool = True
    no_of_rays: int = 1000

    temperature: float = 20
    humidity: float = 50

class coordinatesRequest(BaseModel):
    azimuth: float
    elevation: float

class location_sources(BaseModel):
    x: float
    y:float


@app.get("/room_dimensions")
def read_room_dimensions():
    return {"room_dimensions": {"width": room_var.width, "length": room_var.length}}


def initialize_hrtf_variables(dataset_number: int):
    global hrtf_dir_LISTEN, _LISTEN
    hrtf_dir_LISTEN = f'HRTFsets/LISTEN/IRC_{dataset_number}/COMPENSATED/WAV/IRC_{dataset_number}_C/*.wav'
    _LISTEN = glob.glob(hrtf_dir_LISTEN)
    _LISTEN.sort()

@app.post("/user_characteristics/")
def choose_dataset(person: datasetCharacteristic):

    #unpacking the user characteristics
    sex = person.sex
    hairstyle = person.hairstyle
    description = person.description

    # LISTEN HRTF dataset - 10 datasets
    datasets = [
        {'id':'1002','sex': 'Male', 'hairstyle': 'Long curly hair', 'description': ' '},
        {'id':'1003','sex': 'Male', 'hairstyle': 'Very short', 'description': 'Wear glasses'},
        {'id':'1004','sex': 'Male', 'hairstyle': 'Short', 'description': 'Wear glasses'},
        {'id':'1007','sex': 'Male', 'hairstyle': 'Short', 'description': 'Tall'},
        {'id':'1009','sex': 'Female', 'hairstyle': 'Middle long', 'description': ' '},
        {'id':'1012','sex': 'Male', 'hairstyle': 'Bulky', 'description': ' '},
        {'id':'1014','sex': 'Female', 'hairstyle': 'Long', 'description': ' '},
        {'id':'1016','sex': 'Female', 'hairstyle': 'Bulky', 'description': ' '},
        {'id':'1022','sex': 'Female', 'hairstyle': 'Middle Length', 'description': 'Tall and straight'},
        {'id':'1025','sex': 'Female', 'hairstyle': 'Very short, straight hair', 'description': ' '},
    ]

    def similarity_score(s1, s2):
        return SequenceMatcher(None, s1, s2).ratio()

    #finding the best dataset match
    def find_closest_match(sex, hairstyle, description):
        best_match = None
        best_score = 0
        for dataset in datasets:
            score = similarity_score(sex, dataset['sex']) + similarity_score(hairstyle, dataset['hairstyle']) + similarity_score(description, dataset['description'])
            if score > best_score:
                best_match = dataset
                best_score = score
        return best_match

    closest_match = find_closest_match(sex, hairstyle, description)
    print("Closest ID:", closest_match['id'])

    global dataset_number
    dataset_number = closest_match['id']
    initialize_hrtf_variables(dataset_number)
    
    #redis
    person_json = json.dumps(person.model_dump())
    print("Person:",person_json)
    data = {'dataset_selection':'true','dataset_number': dataset_number}
    redis.xadd('Dataset_selection', {'dataset_selection': 'true', 'dataset_number': dataset_number, 'person': person_json}, id='*', maxlen=1, approximate=False)

    return {"message": f"Success: Initialised HRTF dataset:{dataset_number}","data_received": person}
 
#set the audio sources
@app.post("/set_audio_sources")
def set_audio_sources(source1: str, source2: str):
    global source1_filename, source2_filename, source1_filepath, source2_filepath
    source1_filename = source1
    source2_filename = source2
    source1_filepath = "raw_audio/"+source1
    source2_filepath = "raw_audio/"+source2
    
    #redis
    data = {'audio_sources_set':'true','source1': source1, 'source2': source2}
    redis.xadd('current_sources', data, id='*', maxlen=1,approximate=False)
    
    return {"message": "Success: Audio sources set", "source1": source1, "source2": source2}

@app.get("/")
def root():
    return {"Message": "Server active: This is a set of endpoints for audio processing."}

@app.post("/room_initialisation")
def room_initialisation(room: roomSetup = Body(...,embed=True)):
    global room_var
    room_var = room

    #redis
    room_json = json.dumps(room.model_dump())
    redis.xadd('room_initialisation', {'room_set': 'True', 'room': room_json}, id='*', maxlen=1, approximate=False)
    
    return {"message": "Success: Room data received"}

@app.get("/datapoints")
def read_datapoints():
    azimuths, elevations = [], []
    for file_path in _LISTEN:
        match = re.search(r'T(\d+)_P(\d+)', file_path)
        if match:
            azimuth, elevation = map(int, match.groups())
            azimuths.append(azimuth)
            elevations.append(elevation)
        else:
            print("No matches found")

    # Convert azimuth and elevation to Cartesian coordinates
    r = 1.95  # Unit sphere radius
    azimuths_rad = np.radians(azimuths)
    elevations_rad = np.radians(elevations)
    x = r * np.cos(elevations_rad) * np.cos(azimuths_rad)
    y = r * np.cos(elevations_rad) * np.sin(azimuths_rad)
    z = r * np.sin(elevations_rad)

    return {"All azimuth and elevation pair":{str(i): {"azimuth": azimuths[i], "elevation": elevations[i]} for i in range(len(azimuths))},
            "All Cartesian coordinates":{str(i): {"x": x[i], "y": y[i], "z": z[i]} for i in range(len(x))}}

@app.get("/closest_point")
def find_closest(azimuth: int = Query(...), elevation: int = Query(...)):
    closest_azimuth = min(_LISTEN, key=lambda x: abs(int(re.search(r'T(\d+)_P', x).group(1)) - azimuth))
    closest_elevation = min(_LISTEN, key=lambda x: abs(int(re.search(r'_P(\d+)', x).group(1)) - elevation))
    return {"closest_azimuth": int(re.search(r'T(\d+)_P', closest_azimuth).group(1)),
            "closest_elevation": int(re.search(r'_P(\d+)', closest_elevation).group(1))}

#this endpoint is used to stream raw audio file
@app.get("/stream_raw_audio/{file_path}")
def stream_raw_audio(file_path: str):
    file_path = "raw_audio/"+file_path

    if not os.path.exists(file_path):
        return {"error": "File not found"}
    
    def generate_audio():
        with open(file_path, "rb") as audio_file:
            while True:
                chunk = audio_file.read(512)
                if not chunk:
                    break
                yield chunk

    return StreamingResponse(generate_audio(), media_type="audio/wav")

#stream unprocessed combined audio from set audio sources
@app.get("/combined_unprocessed_audio")
async def stream_combined_audio():
    [sig0,sf_s0] = librosa.load(f"{source1_filepath}",offset=0,mono=True,sr=48000)
    [sig1,sf_s1] = librosa.load(f"{source2_filepath}",offset=0,mono=True,sr=48000)

    target_len = np.max([len(sig0),len(sig1)])
    pad0 = target_len - len(sig0)
    pad1 = target_len - len(sig1)
    
    s0 = np.pad(sig0,(0,pad0),'constant')
    s1 = np.pad(sig1,(0,pad1),'constant')

    #make a mono track
    s0 = (s0 + s1)/2
    s1 = s0

    #making a single track
    bin_mix = np.vstack([s0,s1]).transpose()
    bin_mix = bin_mix/np.max(np.abs(bin_mix))

    #saving the binaural track
    sf.write('processed_audio/combined_unprocessed/unprocessed_audio.wav',bin_mix,48000)
    
    return StreamingResponse(open('processed_audio/combined_unprocessed/unprocessed_audio.wav', 'rb'), media_type="audio/wav")

@app.get("/audio")
async def get_audio(range: str = None):
    
    file_path = main_process()
    file_size = os.path.getsize(file_path)
    start, end = 0, file_size - 1

    if range:
        start, end = map(int, range.replace("bytes=", "").split("-"))
        end = min(end, file_size - 1)

    headers = {
        "Content-Type": "audio/wav",
        "Content-Length": str(end - start + 1),
        "Content-Range": f"bytes {start}-{end}/{file_size}"
    }

    return StreamingResponse(open(file_path, "rb"), headers=headers, status_code=206 if range else 200)

@app.post("/set_location_sources")
def set_location_sources(s1: location_sources = Body(...),s2:location_sources = Body(...),human: location_sources = Body(...),head: list[int] = None):
    global source1,source2,head_pose,human_location
    source1 = s1
    source2 = s2
    head_pose = head
    human_location = human

    #redis
    json_s1 = json.dumps(s1.model_dump())
    json_s2 = json.dumps(s2.model_dump())
    json_head = json.dumps(head)
    json_human = json.dumps(human.model_dump())
    data = {'source1': json_s1, 'source2': json_s2, 'head_pose': json_head, 'human_location': json_human}
    redis.xadd('source_location_stream',data, id='*', maxlen=1, approximate=False)
    
    return {"message":"Success: Location of sources set"}

#correcting the location of the sources
def source_vector_correction(source1: location_sources, source2: location_sources):
    human_coordinate = human_location

    source1 = location_sources(x=source1.x,y=-source1.y)
    source2 = location_sources(x=source2.x,y=-source2.y)
    
    #human coordinte correction as stereo vision will give z (i.e y over here) as negative
    human_coordinate = location_sources(x= human_coordinate.x,y=-human_coordinate.y)

    #vector correction
    s1_vector = location_sources(x=source1.x-human_coordinate.x,y=source1.y-human_coordinate.y)
    s2_vector = location_sources(x=source2.x-human_coordinate.x,y=source2.y-human_coordinate.y)

    #distance between human and object
    distance_s1 = np.sqrt(s1_vector.x**2 + s1_vector.y**2)
    distance_s2 = np.sqrt(s2_vector.x**2 + s2_vector.y**2)

    #redis
    s1 = json.dumps(s1_vector.model_dump())
    s2 = json.dumps(s2_vector.model_dump())
    human = json.dumps(human_coordinate.model_dump())
    data = {'Source1': s1, 'Source2': s2, 'Human': human,'S1_distance': distance_s1, 'S2_distance': distance_s2}
    redis.xadd('source_location_correction_stream', data, id='*', maxlen=1, approximate=False)

    
    print("distances: ", distance_s1,distance_s2)
    
    return {"Source1":s1_vector,"Source2":s2_vector}

#calculating the angle difference between the angle given by video_stream(head pose estimation)
@app.post("/angle_calculation")
def angle_calculation(source1: location_sources, source2: location_sources):
    global redis,head_pose
    #rotate the vector by Head pose estimation angle
    def rotate_vector(angle_degrees,vector = [0,1]):
    # Convert angle to radians
        angle_rad = np.radians(angle_degrees)
    
        # Rotation matrix
        rotation_matrix = np.array([[np.cos(angle_rad), -np.sin(angle_rad)],
                                    [np.sin(angle_rad), np.cos(angle_rad)]])

        rotation_matrix = np.round(rotation_matrix, 3)
        
        # Convert the vector to a column vector
        vector_column = np.array(vector).reshape((2, 1))

        # Perform matrix multiplication to rotate the vector
        rotated_vector_column = np.dot(rotation_matrix, vector_column)

        # Convert the result back to a 1D array
        rotated_vector = rotated_vector_column.flatten()

        return rotated_vector.tolist()

    def angle_between_vectors(vector_a, vector_b):
        # Calculate dot product
        dot_product = np.dot(vector_a, vector_b)

        # Calculate magnitudes
        magnitude_a = np.linalg.norm(vector_a)
        magnitude_b = np.linalg.norm(vector_b)

        # Calculate angle in radians
        cos_theta = dot_product / (magnitude_a * magnitude_b)
        angle_rad = np.arccos(np.clip(cos_theta, -1.0, 1.0))
        angle_deg = round(np.degrees(angle_rad))
        
        # Determine direction of rotation
        rotation_direction = determine_rotation_direction(vector_a, vector_b)

        return angle_deg, rotation_direction

    def determine_rotation_direction(vector_a, vector_b):
        # Calculate cross product
        cross_product = np.cross(vector_a, vector_b)

        # Determine direction of rotation
        if cross_product > 0:
            return 'anticlockwise'
        elif cross_product < 0:
            return 'clockwise'
        else:
            return 'no rotation'
    
    #head pose estimation
    message = redis.xread({'video_stream': '$'}, count=1, block=0)
    head_pose = message[0][1][0][1]
    head_pose_az = int(head_pose["Azimuth"]);head_pose_el = int(head_pose["Elevation"])
    
    if head_pose['Camera'] == 'Logitech2':
        head_pose_az = head_pose_az + 180
    
    print("Head pose values_stream:",head_pose_az,head_pose_el)

    #head_pose_az = head_pose[0];head_pose_el = head_pose[1]
    
    #redis
    data = {'head_pose': json.dumps(head_pose)}

    redis.xadd('head_pose_stream', data, id='*', maxlen=1, approximate=False)

    #adjust the basis vector according to the head pose
    rotated_vector = rotate_vector(head_pose_az)

    #print(rotated_vector)
    azimuth_s1, direction_s1 = angle_between_vectors(np.array([source1.x,source1.y]), rotated_vector)
    azimuth_s2, direction_s2 = angle_between_vectors(np.array([source2.x,source2.y]), rotated_vector)
    elevation_s1 = -head_pose_el;elevation_s2 = -head_pose_el

    #correcting the azimuth and elevation values acording to the dataset
    if direction_s1 == "anticlockwise":
        azimuth_s1 = 360 - azimuth_s1
    if direction_s2 == "anticlockwise":
        azimuth_s2 = 360 - azimuth_s2

    if elevation_s1 < 0:
        elevation_s1 = 360 + elevation_s1
    if elevation_s2 < 0:
        elevation_s2 = 360 + elevation_s2

    #redis
    data = {"values":json.dumps([(azimuth_s1, elevation_s1), (azimuth_s2, elevation_s2)])}
    print(data)
    redis.xadd('angle_calculation_stream', data, id='*', maxlen=1, approximate=False)
    
    return {"Source1":{"dataset azimuth":azimuth_s1,"dataset elevation":elevation_s1,"direction":direction_s1},
            "Source2":{"dataset azimuth":azimuth_s2,"dataset elevation":elevation_s2,"direction":direction_s2}}

path = None
@app.get("/process_audio")
def stream_audio():
    print("processing audio")
    main_process()

@app.get("/stream_audio")
def stream_raw_audio():

    def generate_audio(path):
            with open(path,"rb") as audio_file:
                while True:
                    chunk = audio_file.read(1024)
                    if not chunk:
                        break
                    yield chunk

    return StreamingResponse(generate_audio(path), media_type="audio/wav")

def main_process():
    global path
    result = source_vector_correction(source1,source2)
    print("the corrected vectors: ",result)
    print(source1,source2)
    result = angle_calculation(result["Source1"],result["Source2"])
    print("the angles: ",result)
    
    coordinate1 = coordinatesRequest(azimuth=result["Source1"]["dataset azimuth"], elevation=result["Source1"]["dataset elevation"])
    coordinate2 = coordinatesRequest(azimuth=result["Source2"]["dataset azimuth"], elevation=result["Source2"]["dataset elevation"])
    
    #find the closest point in the dataset
    new_coordinate1 = find_closest(coordinate1.azimuth, coordinate1.elevation)
    new_coordinate2 = find_closest(coordinate2.azimuth, coordinate2.elevation)
    print("new coordinates: ",new_coordinate1,new_coordinate2)

    #convert new coordinates to coordinatesRequest object
    new_coordinate1 = coordinatesRequest(azimuth=new_coordinate1["closest_azimuth"], elevation=new_coordinate1["closest_elevation"])
    new_coordinate2 = coordinatesRequest(azimuth=new_coordinate2["closest_azimuth"], elevation=new_coordinate2["closest_elevation"])

    distance_cue_process(f"{source1_filepath}", source1)
    distance_cue_process(f"{source2_filepath}", source2)
    path = hrtf_process(new_coordinate1, new_coordinate2)
    print('path:',path)
    return path


def distance_cue_process(inputfile, source_location: location_sources):
    global room_var
    room = room_var
    room_dim = [room.width,room.length, 2]
    m = pra.make_materials(
    ceiling=room.ceiling,
    floor=room.floor,
    east=room.east,
    west=room.west,
    north=room.north,
    south=room.south,
    )
    room3D = pra.ShoeBox(room_dim, materials=m,fs=16000, max_order=room.reflection_order,air_absorption=room.isabsorption, ray_tracing=room.israytracing,temperature=room.temperature,humidity=room.humidity,use_rand_ism = True, max_rand_disp = 0.05)
    microphone = [room.width/2, room.length/2, 1]
    source_modified = [source_location.x+room.width/2, source_location.y+room.length/2, 1]
    print("source_location",source_modified)

    if room.israytracing:
        print("Ray tracing enabled")
        room3D.set_ray_tracing(n_rays=room.no_of_rays)
   
    if room3D.is_inside(source_modified):
        room3D.add_source(source_modified)

    if room3D.is_inside(microphone):
        room3D.add_microphone(microphone)

    room3D.compute_rir()
    rir = room3D.rir[0][0]

    t60 = pra.experimental.measure_rt60(rir, fs=room3D.fs) * 100 
    print("calculated RT60: ",t60)
    
    #redis
    redis.xadd('reverb_generated', {'source':inputfile,'Reverb': f'{t60}'}, id='*', maxlen=2, approximate=False)

    [signal, fs] = librosa.load(inputfile, mono=True, sr=16000)
    room3D.sources[0].signal = signal
    room3D.simulate()

    #write the output to a file | mono
    output_file = f"processed_audio/intermediate/room_{inputfile.split('/')[-1]}"
    sf.write(output_file, room3D.mic_array.signals[0, :], fs)

def hrtf_process(coordinate1: coordinatesRequest, coordinate2: coordinatesRequest):
    global no_of_tracks_generated
    
    azimuth1 = int(coordinate1.azimuth);elevation1 = int(coordinate1.elevation)
    azimuth2 = int(coordinate2.azimuth);elevation2 = int(coordinate2.elevation)

    #take freq domain -faster convolution
    hrir1 = f"HRTFsets/LISTEN/IRC_{dataset_number}/COMPENSATED/WAV/IRC_{dataset_number}_C/IRC_{dataset_number}_C_R0195_T{azimuth1:03d}_P{elevation1:03d}.wav"
    hrir2 = f"HRTFsets/LISTEN/IRC_{dataset_number}/COMPENSATED/WAV/IRC_{dataset_number}_C/IRC_{dataset_number}_C_R0195_T{(azimuth2):03d}_P{elevation2:03d}.wav"

    HRIR0,FS_H0 = librosa.load(hrir1,sr=48000,mono=False)
    HRIR1,FS_H1 = librosa.load(hrir2,sr=48000,mono=False)
    
    # #fast fourier of HRIR
    # nfft = 256
    # HRTF0 = np.fft.fft(HRIR0.T,n=nfft,axis=0)
    # HRTF1 = np.fft.fft(HRIR1.T,n=nfft,axis=0)

    [sig0,sf_s0] = librosa.load(f"processed_audio/intermediate/room_{source1_filename}",offset=0,duration=5,mono=True,sr=48000)
    [sig1,sf_s1] = librosa.load(f"processed_audio/intermediate/room_{source2_filename}",offset=0,duration=5,mono=True,sr=48000)

    #convolution
    s0L = signal.fftconvolve(sig0,HRIR0[0,:])
    s0R = signal.fftconvolve(sig0,HRIR0[1,:])
    s1L = signal.fftconvolve(sig1,HRIR1[0,:])
    s1R = signal.fftconvolve(sig1,HRIR1[1,:])

    #padding
    target_lenL = np.max([len(s0L),len(s1L)])
    target_lenR = np.max([len(s0R),len(s1R)])

    pad0L = target_lenL - len(s0L)
    pad1L = target_lenL - len(s1L)

    pad0R = target_lenR - len(s0R)
    pad1R = target_lenR - len(s1R)

    s0L = np.pad(s0L,(0,pad0L),'constant')
    s0R = np.pad(s0R,(0,pad0R),'constant')
    s1L = np.pad(s1L,(0,pad1L),'constant')
    s1R = np.pad(s1R,(0,pad1R),'constant')

    #adding individual channels
    L = s0L + s1L
    R = s0R + s1R

    #making a single stereo track
    bin_mix = np.vstack([L,R]).transpose()
    bin_mix = bin_mix/np.max(np.abs(bin_mix))

    #saving the binaural track
    no_of_tracks_generated += 1
    path = f'processed_audio/final/binaural{no_of_tracks_generated}.wav'
    sf.write(path,bin_mix,48000)
    print("Binarual track generated")

    #redis
    redis.xadd('audio_processing_logs', {'tracks_generated': f'{no_of_tracks_generated}'}, id='*', maxlen=1, approximate=False)
    return path

if __name__ == '__main__':
    #initialise functions  to be run at the start
    firebase_init()
    redis_init()
    directory_init()
    copy_files()
    #sound_normalisation()
    redis.xadd("AudioServerStatus", {"as_active": "online"}, id='*', maxlen=1, approximate=False)
    uvicorn.run(app, host='0.0.0.0', port=8000)
