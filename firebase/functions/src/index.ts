import {initializeApp} from "firebase-admin/app";
import {setGlobalOptions} from "firebase-functions/v2";

initializeApp();

// All PairUp functions run in Mumbai, next to Firestore.
setGlobalOptions({region: "asia-south1"});

// Functions are added from Phase 5 onwards (onSwipeCreated, onMessageCreated, ...).
