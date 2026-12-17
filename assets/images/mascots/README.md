# Mascot Pixel Sprites

When your pixel-art sprites for **Matcha** and **Strawberry** are ready:

1. Export them from your pixel editor (`.pxo`) as transparent PNGs (for example `32x32` or `64x64`).
2. Save them here as:
   - `assets/images/mascots/matcha.png`
   - `assets/images/mascots/strawberry.png`
3. Register `assets/images/mascots/` under `flutter: assets:` in `pubspec.yaml`.
4. Pass `assetPath` into `MascotAvatar` — it renders with `FilterQuality.none` so every pixel stays crisp on Android screens.
