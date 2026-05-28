# [Tên Mod] — Venice Unleashed BF3 Mod

This is a VU (Venice Unleashed) mod for Battlefield 3. Use the `vu-modding` skill for all VeniceEXT API references.

## Cấu trúc mod

```
/mod.json
/ext/
  client/__init__.lua
  server/__init__.lua
  shared/__init__.lua
/WebUI/          (nếu có UI)
  index.html
  style.css
  script.js
  sounds/
/ui.vuic         (compiled WebUI)
```

## Thông tin mod

- **Tên:** [Tên mod]
- **Version:** 1.0.0
- **Mô tả:** [Mô tả ngắn]

## Tính năng chính

- [Tính năng 1]
- [Tính năng 2]

## Lưu ý kỹ thuật

- [Ghi chú về logic đặc biệt, bug đã biết, hoặc constraint quan trọng]

## Hướng dẫn build WebUI

```
vuicc.exe "WebUI" "ui.vuic"
```
