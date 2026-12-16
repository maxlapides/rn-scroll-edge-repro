# Scroll edge effects after Fabric reuses a ScrollView

Small iOS app for [react-native#60863](https://github.com/react/react-native/issues/60863). It compares a horizontal row mounted on screen A with the vertical scroll view from a popped native-stack screen B. A never sets `scrollEdgeEffects`.

## Run

Use Node 22.11+ (or Node 24), CocoaPods, Xcode 26+ and an iOS 26+ simulator. The original visual report was on iOS 27.

```sh
npm ci
(cd ios && pod install)
open ios/ScrollEdgeRepro.xcworkspace
```

In Xcode select the ScrollEdgeRepro scheme and an iPhone simulator. Run `npm start` in the project root before running the Debug scheme, or choose Release under Edit Scheme → Run to bundle the JS.

## Compare a fresh row with a recycled one

1. On a fresh launch, tap **Mount row**. Note the values for A at the bottom of the screen. Tap **Unmount row**.
2. Tap **Push B (marked)**. Wait for the readout to show `top=hard bottomHidden=true`. These settings are deliberately distinctive.
3. Use the navigation bar to go back. Wait for the transition to finish and tap **Mount row**.
4. Check for **Same UIScrollView as B**. If you get a different instance, unmount the row and repeat steps 2–3.

**Expected** — A should match the fresh row even if Fabric reused B’s scroll view. If A still shows `top=hard bottomHidden=true` on the same instance, both settings survived reuse.

To try the original visual case, repeat with **Push B (defaults)**. Look for a persistent blur across the top of the chips. Automatic style and a visible edge can also be defaults on a fresh view, so those values alone cannot establish a leak.

## How it works

[App.js](App.js) contains both screens and the only edge configuration. The row mounts on a separate button press after the pop so it can receive B’s recycled view. [SceneDelegate.swift](ios/ScrollEdgeRepro/SceneDelegate.swift) locates each scroll view via a child’s test ID and reads its top style and bottom visibility. It keeps a weak reference to B’s scroll view and compares it with A’s using Swift object identity (`===`). The readout never sets either property.

Built from the iOS portion of the [React Native Community template](https://github.com/react-native-community/template) with React Native 0.88.2, react-native-screens 4.31.0 and @react-navigation/native-stack 7.21.2.
