import { harTasks } from '@ohos/hvigor-ohos-plugin';
import { existsSync } from 'fs';
import { resolve } from 'path';

const requiredLibrary = resolve(
  __dirname,
  'libs',
  'arm64-v8a',
  'libsmb2.so',
);

if (!existsSync(requiredLibrary)) {
  throw new Error(
    '[dart_smb2] Missing ohos/libs/arm64-v8a/libsmb2.so. ' +
      'Run ./ohos/build_ohos_libsmb2.sh before building the app.',
  );
}

export default {
  system: harTasks,
  plugins: [],
};
