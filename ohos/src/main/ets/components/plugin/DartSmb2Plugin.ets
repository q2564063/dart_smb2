import {
  FlutterPlugin,
  FlutterPluginBinding,
} from '@ohos/flutter_ohos';

/**
 * Registers the FFI plugin with Flutter. SMB calls are made directly from
 * Dart through libsmb2.so, so no platform channel is required.
 */
export default class DartSmb2Plugin implements FlutterPlugin {
  getUniqueClassName(): string {
    return 'DartSmb2Plugin';
  }

  onAttachedToEngine(_binding: FlutterPluginBinding): void {
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
  }
}
