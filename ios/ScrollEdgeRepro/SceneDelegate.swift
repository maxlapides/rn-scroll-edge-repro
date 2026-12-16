import React
import React_RCTAppDelegate
import ReactAppDependencyProvider
import UIKit

class SceneDelegate: RCTDefaultReactNativeFactoryDelegate, UIWindowSceneDelegate {
  var window: UIWindow?
  var reactNativeFactory: RCTReactNativeFactory?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else {
      return
    }

    dependencyProvider = RCTAppDependencyProvider()
    reactNativeFactory = RCTReactNativeFactory(delegate: self)
    window = UIWindow(windowScene: windowScene)

    #if DEBUG
    let devMenuConfiguration = RCTDevMenuConfiguration(
      devMenuEnabled: true,
      shakeGestureEnabled: true,
      keyboardShortcutsEnabled: true
    )
    reactNativeFactory?.devMenuConfiguration = devMenuConfiguration
    #endif

    reactNativeFactory?.startReactNative(
      withModuleName: "ScrollEdgeRepro",
      in: window,
      connectionOptions: connectionOptions
    )

    if #available(iOS 26.0, *), let window {
      EdgeReadout().install(in: window)
    }
  }

  func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    RCTLinkingManager.scene(scene, openURLContexts: URLContexts)
  }

  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    RCTLinkingManager.scene(scene, continue: userActivity)
  }

  override func bundleURL() -> URL? {
    #if DEBUG
    RCTBundleURLProvider.sharedSettings().jsBundleURL(forBundleRoot: "index")
    #else
    Bundle.main.url(forResource: "main", withExtension: "jsbundle")
    #endif
  }
}

// Read only. Find the enclosing UIScrollView from a testID inside its content.
@available(iOS 26.0, *)
private final class EdgeReadout: UILabel {
  private weak var previous: UIScrollView?
  private var lastB = "B: not sampled"

  func install(in window: UIWindow) {
    numberOfLines = 0
    font = .monospacedSystemFont(ofSize: 14, weight: .medium)
    backgroundColor = .black
    textColor = .white
    textAlignment = .center
    window.addSubview(self)
    translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      leadingAnchor.constraint(equalTo: window.leadingAnchor),
      trailingAnchor.constraint(equalTo: window.trailingAnchor),
      bottomAnchor.constraint(equalTo: window.safeAreaLayoutGuide.bottomAnchor),
      heightAnchor.constraint(equalToConstant: 112)
    ])
    Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] timer in
      MainActor.assumeIsolated {
        guard let self else { timer.invalidate(); return }
        self.sample()
      }
    }
  }

  private func find(_ view: UIView, inside scroll: UIScrollView? = nil) -> (String, UIScrollView)? {
    if let scroll, let id = view.accessibilityIdentifier, id == "list" || id == "row" {
      return (id, scroll)
    }
    for child in view.subviews {
      if let match = find(child, inside: (view as? UIScrollView) ?? scroll) { return match }
    }
    return nil
  }

  private func sample() {
    guard let window else { return }
    var current = "A: row unmounted"
    if let (id, scroll) = find(window) {
      let top = scroll.topEdgeEffect.style
      let style = top == .hard ? "hard" : top == .soft ? "soft" : "automatic"
      let state = "top=\(style) bottomHidden=\(scroll.bottomEdgeEffect.isHidden)"
      if id == "list" {
        previous = scroll
        lastB = "B: \(state)"
        current = "Go back, then mount the row"
      } else {
        let reuse = previous == nil ? "No B to compare" :
          (scroll === previous ? "Same UIScrollView as B" : "Different UIScrollView")
        current = "A: \(state)\n\(reuse)"
      }
    }
    text = "\(lastB)\n\(current)"
  }
}
