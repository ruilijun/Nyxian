# Nyxian zh-Hans (runtime dylib)

This branch carries a loadable translation dylib for Nyxian instead of a full
rebuild. make all is replaced by a short path that:

1. compiles i18n/*.m into libnxzh.dylib against the iPhoneOS SDK,
2. downloads the official 0.11.4 Nyxian.ipa,
3. adds @executable_path/Frameworks/libnxzh.dylib to the executable and
   repacks the bundle.

The dylib swizzles the UIKit text setters, so every string already compiled into
the app is translated at draw time; zh-Hans.lproj is not needed.
