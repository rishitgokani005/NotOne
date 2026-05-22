# Flutter ProGuard/R8 Rules

# Keep Firebase classes
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Keep Firestore classes
-keep class com.google.firebase.firestore.** { *; }
-keep interface com.google.firebase.firestore.** { *; }

# Keep data models
-keep class com.example.notone.models.** { *; }

# Specific for Firestore to prevent tree-shaking of @PropertyName annotations
-keepattributes Signature
-keepattributes *Annotation*
-keep public class com.google.firebase.firestore.FirebaseFirestoreSettings { public *; }
