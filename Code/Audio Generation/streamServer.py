import json
import math
import signal
import time
from fastapi import FastAPI
import uvicorn
from fastapi.middleware.cors import CORSMiddleware
from redis import Redis
import os

import firebase_admin
import google.cloud
from firebase_admin import credentials, firestore


app = FastAPI()

#ip = '192.168.0.177' #static
ip = None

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


def initialize_redis_client():
    global ip
    # client initialization
    redis = Redis(host=ip, port=6379,password='soundscape',decode_responses=True)
    #redis = Redis(host=ip, port=6379,decode_responses=True)

    #clear initially all the streams
    
    redis.delete("audio_processing_logs")
    redis.delete("Dataset_selection")
    redis.delete("room_initialisation")
    redis.delete("current_sources")
    redis.delete("source_location_stream")
    redis.delete("source_location_correction_stream")
    redis.delete("angle_calculation_stream")
    redis.delete("reverb_generated")
    redis.delete("stream1")
    redis.delete("stream2")
    redis.delete("head_pose_stream")

    print("Redis: "+str(redis.ping())+'\n')


    return redis


#global calls
firebase_init()
client = initialize_redis_client()
client.xadd("RedisStreamServerStatus", {"rs_active": "online"}, id='*', maxlen=1, approximate=False)

def cleanup_before_exit():
    client.xadd("RedisStreamServerStatus", {"rs_active": "offline"}, id='*', maxlen=1, approximate=False)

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

i = 0
@app.get("/demo")
def read_root():
    global i
    time.sleep(1)
    i = i + 1
    return {"message": str(i)}

@app.get("/server_status")
def read_root():
    message = client.xread({"RedisStreamServerStatus": "0-0","AudioServerStatus":"0-0","logitechStreamStatus": "0-0","HPE1Status":"0-0","HPE2Status":"0-0"}, count=1)
    
    try:
        redisStreamServer = message[0][1][0][1]["rs_active"]
        audioServer = message[1][1][0][1]["as_active"]
        logitechServer =  message[2][1][0][1]["vs_active"]
        HPE1server = message[3][1][0][1]["hpe1_active"]
        HPE2server = message[4][1][0][1]["hpe2_active"]
        redisStreamServer = redisStreamServer == "online"
        audioServer = audioServer == "online"
        logitechServer = logitechServer == "online"
        HPE1server = HPE1server == "online"
        HPE2server = HPE2server == "online"
        # logitechServer = True
    except:
        redisStreamServer = False
        audioServer = False
        logitechServer = False
        HPE1server = False
        HPE2server = False
    
    return {"rs_active": redisStreamServer, "as_active": audioServer, "vs_active": logitechServer, "hpe1_active": HPE1server, "hpe2_active": HPE2server}

@app.get("/directory_size")
def directory_size():
    directory_path = "processed_audio"
    total_size = 0

    for dirpath, dirnames, filenames in os.walk(directory_path):
        for f in filenames:
            fp = os.path.join(dirpath, f)
            total_size += os.path.getsize(fp)

    def convert_size(size_bytes):
        if size_bytes == 0:
            return "0B"
        size_name = ("B", "KB", "MB", "GB")
        i = int(math.floor(math.log(size_bytes, 1024)))
        p = math.pow(1024, i)
        s = round(size_bytes / p, 2)
        return "%s %s" % (s, size_name[i])


    size_in_human_readable_format = convert_size(total_size)

    return {"directory_size": size_in_human_readable_format}
    
@app.get("/client_stat")
def read_root():
    message = client.info()
    if message == {}:
        return {"no_of_clients": "N/A", "used_memory": "N/A", "total_writes": "N/A", "total_reads": "N/A", "total_topics_published": "N/A"}
    
    return {"no_of_clients": str(message["connected_clients"]), "used_memory": message["used_memory_human"], "total_writes": str(message["total_writes_processed"]), "total_reads": str(message["total_reads_processed"]), "total_topics_published": str(message["db0"]["keys"])}

@app.get("/tracks_number")
def read_tracks_number():
    message = client.xread({"audio_processing_logs": "$"}, count=1, block=100)  # Wait for max 5 seconds (5000 milliseconds) for a new message
    if message:
        pass
    else:
        message = client.xread({"audio_processing_logs": "0-0"}, count=1)
    
    if message == []:
        return {"tracks_number": "N/A"}
    
    return {"tracks_number":int(message[0][1][0][1]["tracks_generated"])}

@app.get("/user_characteristics")
def read_user_characteristics():
    message = client.xread({"Dataset_selection": "$"}, count=1, block=100) 
    if message:
        pass
    else:
        message = client.xread({"Dataset_selection": "0-0"}, count=1)
    
    if message == []:
        return {"dataset_number": "N/A", "person": "N/A"}

    dataset_number = message[0][1][0][1]["dataset_number"]
    person = message[0][1][0][1]["person"]
    person = json.loads(person)
    
    return {"dataset_number": dataset_number, "person_sex": person["sex"], "person_hairstyle": person["hairstyle"], "person_description": person["description"]}

@app.get("/room_characteristics")
def read_room_characteristics():
    message = client.xread({"room_initialisation": "$"}, count=1, block=100)
    if message:
        pass
    else:
        message = client.xread({"room_initialisation": "0-0"}, count=1)
    
    if message == []:
        return {"room_description": "N/A"}
    
    room = json.loads(message[0][1][0][1]["room"])
    #print(room)
    return {"room_description": room}

@app.get("/current_sources")
def read_current_sources():
   message = client.xread({"current_sources": "$"}, count=1, block=1000)
   if message:
         pass
   else:
        message = client.xread({"current_sources": "0-0"}, count=1)
   
   if message == []:
        return {"sources": "N/A"}
   
   #sources = json.loads(message)
   sources = message[0][1][0][1]
   return {"sources": sources}
    
@app.get("/source_location")
def read_current_location():
    message = client.xread({"source_location_stream": "$"}, count=1, block=100)
    if message:
        pass
    else:
        message = client.xread({"source_location_stream": "0-0"}, count=1)
    
    if message == []:
        return {"source1": "N/A", "source2": "N/A", "human_location": "N/A"}
    
    s1 = json.loads(message[0][1][0][1]["source1"])
    s2 = json.loads(message[0][1][0][1]["source2"])
    human = json.loads(message[0][1][0][1]["human_location"])
    return {"source1": s1, "source2": s2, "human_location": human}

message = None
@app.get("/audio_stats")
def read_audio_stats(i: int):
    #return {"source": "N/A", "source_distance": "N/A", "source_angle": "N/A", "source_reverb": "N/A"}
    global message
    if message != None and i == 2:
        s2 = json.loads(message[0][1][0][1]["Source2"])
        s2_dist = str(format(float(message[0][1][0][1]["S2_distance"]), ".3f")) + ' meters'
        s2_angle = json.loads(message[1][1][0][1]["values"])[1]
        s2_reverb = "{:.3f} ms".format(float(message[2][1][1][1]["Reverb"]))
        
        message = None
        return {"source": s2, "source_distance": s2_dist, "source_angle": s2_angle, "source_reverb": s2_reverb}
            
    message = client.xread({"source_location_correction_stream": "$","angle_calculation_stream": "$","reverb_generated": "$"}, count=2, block=100)
    if message:
        pass
    else:
        message = client.xread({"source_location_correction_stream": "0-0","angle_calculation_stream": "0-0","reverb_generated": "0-0"}, count=2)

    if message == []:
        return {"source": "N/A", "source_distance": "N/A", "source_angle": "N/A", "source_reverb": "N/A"}
    
    s1 = json.loads(message[0][1][0][1]["Source1"])
    s1_dist = str(format(float(message[0][1][0][1]["S1_distance"]), ".3f")) + ' meters'
    s1_angle = json.loads(message[1][1][0][1]["values"])[0]
    s1_reverb = "{:.3f} ms".format(float(message[2][1][0][1]["Reverb"]))
    
    return {"source": s1, "source_distance": s1_dist, "source_angle": s1_angle, "source_reverb": s1_reverb}

@app.get("/video_stats")
def read_video_stats():

            # format of response

            #   "video_stats": {
            #     "Camera": "Logitech1",
            #     "Elevation": "30",
            #     "Azimuth": "-30",
            #     "relative_time": "2"
            #   }


    message1 = client.xread({"stream1": "$"}, count=1, block=100)
    message2 = client.xread({"stream2": "$"}, count=1,block=100)

    if message1:
        pass
    else:
        message1 = client.xread({"stream1": "0-0"}, count=1)
    
    if message2:
        pass
    else:
        message2 = client.xread({"stream2": "0-0"}, count=1)

    
    if message1 == [] and message2 == []:
        data = {"Camera": "NA","Elevation": "NA","Azimuth": "NA",
                "relative_time": "NA"}
        return {"stream1": data, "stream2": data}
    
    if message1 == [] and message2 != []:
        message1 = {"Camera": "NA","Elevation": "NA","Azimuth": "NA",
                "relative_time": "NA"}
        return {"stream1": message1, "stream2": message2[0][1][0][1]}
    
    if message1 != [] and message2 == []:
        message2 = {"Camera": "NA","Elevation": "NA","Azimuth": "NA",
                "relative_time": "NA"}
        return {"stream1": message1[0][1][0][1], "stream2": message2}
    

    return {"stream1": message1[0][1][0][1], "stream2": message2[0][1][0][1]}
    

@app.get("/current_headpose")
def read_current_headpose():
    message = client.xread({"head_pose_stream": "$"}, count=1, block=100)
    if message:
        pass
    else:
        message = client.xread({"head_pose_stream": "0-0"}, count=1)
    
    if message == []:
        return {"headpose": "N/A"}
    
    headpose = json.loads(message[0][1][0][1]["head_pose"])
    return {"headpose": headpose}

if __name__ == '__main__':
    uvicorn.run(app, host='0.0.0.0', port=8001)
