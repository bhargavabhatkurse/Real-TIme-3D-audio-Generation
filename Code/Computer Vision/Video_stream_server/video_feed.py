import signal
from fastapi import FastAPI
from fastapi.responses import StreamingResponse
import cv2
import redis
from fastapi.middleware.cors import CORSMiddleware
import uvicorn

app = FastAPI()
def cleanup_before_exit():
    global client
    client.xadd('logitechStreamStatus', {'vs_active': 'offline'}, id='*', maxlen=1, approximate=False)

def sigint_handler(sig, frame):
    cleanup_before_exit()
    # Raise KeyboardInterrupt again to exit the application
    raise KeyboardInterrupt

signal.signal(signal.SIGINT, sigint_handler)

#middleware for CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

def generate_frames(camera):
    while True:
        success, frame = camera.read()
        if not success:
            break
        else:
            resized_frame = cv2.resize(frame, (640, 480))
            ret, buffer = cv2.imencode('.jpg', frame)
            frame = buffer.tobytes()

        yield (b'--frame\r\n'
                b'Content-Type: image/jpeg\r\n\r\n' + frame + b'\r\n')

@app.get('/')
async def index():
    return {"message": "This api is for streaming video from 4 cameras. Use /cam1, /cam2, /cam3, /cam4 to access the video streams."}

@app.get('/cam1')
async def video1():
    camera1 = cv2.VideoCapture(0)
    return StreamingResponse(generate_frames(camera1), media_type='multipart/x-mixed-replace; boundary=frame')

@app.get('/cam2')
async def video2():
    camera2 = cv2.VideoCapture(1)
    return StreamingResponse(generate_frames(camera2), media_type='multipart/x-mixed-replace; boundary=frame')

@app.get('/cam3')
async def video3():
    camera3 = cv2.VideoCapture(2)
    return StreamingResponse(generate_frames(camera3), media_type='multipart/x-mixed-replace; boundary=frame')

if __name__ == '__main__':
    global client 
    client = redis.Redis(host='localhost', port=6379,password='soundscape')
    client.xadd('logitechStreamStatus', {'vs_active': 'online'}, id='*', maxlen=1, approximate=False)
    uvicorn.run(app, host='0.0.0.0', port=8000)