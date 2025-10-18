# 🎧 Spatial Audio System

This project integrates head pose estimation, audio spatialization, and video streaming to simulate 3D audio perception in real time.

---

## ✅ Requirements

Before running the application, ensure the following servers/services are **running and reachable**:

1. **Redis Server (Broker)**  
   Acts as the message broker for inter-service communication.

2. **Audio Server**  
   Performs audio processing (e.g., HRTF convolution, spatialization).

3. **Redis Backend Server**  
   Stores task states/results to support broker messenger functionalities.

4. **Two Head Pose Estimation Servers (with 2 cameras)**  
   Used to capture and estimate head orientation for dynamic audio rendering.

5. **Video Streaming Server**  
   Streams video feed to maintain synchronization and user interaction.

---

## ⚠️ Limitations

### 1️⃣ Head Pose Estimation
- Accuracy is limited by **low camera sensitivity**.
- Environmental factors (lighting, occlusion, latency) may affect reliability.

### 2️⃣ HRTF (Head-Related Transfer Function)
- **Inter-aural phase differences** vary due to head size and ear separation.
- **Cone of Confusion** is mitigated using head movement and perceptual cues, but not fully eliminated.
- HRTF heavily depends on **head and pinnae shape/orientation**, affecting personalization.

### 3️⃣ HRIR Dataset (Head-Related Impulse Response)
- The sound source should be at **≥ 2 meters distance** (dataset measured at ~1.95 m).
- Dataset does **not include IR for all spatial points** → nearest available point is used (approximation).
- Dataset includes only:
  - **45° below the head**
  - **90° above the head**
- Current HRTF convolution methods suffer from **jagged frequency responses**, leading to **unnatural or less immersive audio**.

---

## 🚀 Future Improvements
- Personalized HRTF capture per user.
- High-resolution HRIR datasets with full spatial coverage.
- Multi-view or depth camera-based head tracking.
- Advanced interpolation / ML-based spatial audio rendering.

---

## 📢 Dataset Usage Disclaimer
This project uses **publicly available datasets** for research and development purposes.  
**We do not own or claim ownership** over any of the datasets used.  
All rights belong to their respective creators.

---

## 📄 License (MIT)

