# Building libsmb2 for OHOS

The checked-in `libs/arm64-v8a/libsmb2.so` is built from the upstream
`libsmb2-6.1` tag (commit `b1b3887993e0cee5242d7fdebc116a0578bf29b8`).
The local patch retries an interrupted `poll()` call, which is required when
the Dart VM or the OHOS runtime delivers a signal during synchronous I/O.
Another local patch supplies the synchronous share-enumeration wrapper expected
by dart_smb2's generated FFI bindings.

Requirements:

- DevEco Studio with the OpenHarmony native SDK installed
- `curl`

Run from the package root:

```sh
./ohos/build_ohos_libsmb2.sh
```

Set `OHOS_SDK` when DevEco Studio is installed outside the default macOS
location. Set `OHOS_PLATFORM_LEVEL` to change the minimum platform API
(the default is 13).

The output is an arm64-v8a shared library at
`ohos/libs/arm64-v8a/libsmb2.so`. The native component is licensed under
LGPL-2.1-or-later; see `THIRD_PARTY_NOTICES.md`.
