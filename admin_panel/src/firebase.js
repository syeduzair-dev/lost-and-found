// 🔧 Replace with your actual Firebase project config
import { initializeApp } from 'firebase/app';
import { getAuth } from 'firebase/auth';
import { getFirestore } from 'firebase/firestore';
import { getStorage } from 'firebase/storage';



const firebaseConfig = {
  apiKey: "AIzaSyBVwVVDVjtIKj7jBJRKHLLUYhWYKXmE2cI",
  authDomain: "lost-found-campus-ad901.firebaseapp.com",
  projectId: "lost-found-campus-ad901",
  storageBucket: "lost-found-campus-ad901.firebasestorage.app",
  messagingSenderId: "408870109617",
  appId: "1:408870109617:web:5a6c18fc4d166d3c283d90",
  measurementId: "G-7FMRVT96F6"
};
const app = initializeApp(firebaseConfig);

export const auth = getAuth(app);
export const db = getFirestore(app);
export const storage = getStorage(app);
export default app;
