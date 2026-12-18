# Design decisions

## The local write is the success boundary

Each draft gets a UUID. Saving inserts a visit with an immediately eligible retry time and removes its draft in one Drift transaction. The row itself holds the queue state. If the app exits after commit but before the worker starts, reopening finds the visit. Repeated submissions with the same ID and same fields reuse the saved record. A conflicting payload cannot overwrite it.

The two screens use go_router, Material 3 and separate Cubits for the form and list. The form can show a photo error while preserving text. List data, refresh status and queue progress can change independently. Dependencies are passed through constructors. The [repository contract](../lib/domain/visit.dart) separates the UI from [SQLite](../lib/data/store.dart).

## Confirmation can be uncertain

The [worker](../lib/application/sync.dart) snapshots eligible IDs and reads one complete visit at a time. Overlapping triggers request another pass. Only the active attempt is in memory. A process exit leaves a durable eligible row.

A 15-second deadline bounds the wait for each reply. A late request may still commit. The [simulator](../lib/data/fake_api.dart) uses the same ID and a SHA-256 fingerprint covering visit fields, timestamp and photo bytes. A repeated upload returns a stable receipt. Only a matching ID, fingerprint and nonempty receipt token allow local acknowledgement. The digest helps detect mismatches and provides no authentication.

Retry delays grow from 2 seconds to 60 seconds plus up to 20% jitter. A server retry time takes precedence over a manual retry. Three consecutive malformed confirmations or an explicit rejection require attention. A local receipt write failure pauses the worker and exposes Retry. No upload is promised during shutdown, suspension or force-stop. A network interface can exist without internet access. Use the simulation controls for those failures.

## Storage and photos

Small photos are stored as SQLite blobs to keep the attachment and visit atomic. The two list queries skip photo bytes. Visible thumbnails load on demand. A separate simulated server copy consumes additional space. Large archives would need another storage design.

The picker requests a resized image and validates its byte count, dimensions and decodability. Android lost-data recovery checks the draft ID before attaching a recovered photo. A picker interruption before durable storage can require reselection. The system picker and its temporary files remain platform-managed.

Databases live in application support storage. Android backup is disabled and iOS requests backup exclusion. The app uses bound SQL parameters and does not log shop details or request broad storage access. The database has no app-level encryption. Removing the app or clearing app storage also removes the simulated service. Do not use customer data in this demo.
