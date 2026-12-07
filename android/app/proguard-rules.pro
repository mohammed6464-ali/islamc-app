# WorkManager loads its Room database implementation by reflection during app startup.
-keep class androidx.work.impl.WorkDatabase { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
