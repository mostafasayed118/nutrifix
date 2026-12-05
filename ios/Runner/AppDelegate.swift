import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  private var privacyCover: UIView?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(showPrivacyCover),
      name: UIApplication.willResignActiveNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(hidePrivacyCover),
      name: UIApplication.didBecomeActiveNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(rehardenStorageOnBackground),
      name: UIApplication.didEnterBackgroundNotification,
      object: nil
    )

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.nutrifix.app/backup",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        switch call.method {
        case "excludeFromBackup":
          guard let arguments = call.arguments as? [String: Any],
                let path = arguments["path"] as? String else {
            result(FlutterMethodNotImplemented)
            return
          }
          do {
            try AppDelegate.protectRecursively(URL(fileURLWithPath: path))
            result(true)
          } catch {
            result(
              FlutterError(
                code: "backup_exclusion_failed",
                message: "Could not protect local files.",
                details: nil
              )
            )
          }
        case "hardenStorage":
          result(self?.hardenExistingStoragePaths() ?? false)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // MARK: - Task switcher privacy cover

  @objc private func showPrivacyCover() {
    guard privacyCover == nil, let hostView = window else { return }
    let cover = UIVisualEffectView(effect: UIBlurEffect(style: .regular))
    cover.frame = hostView.bounds
    cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    cover.isUserInteractionEnabled = false
    hostView.addSubview(cover)
    privacyCover = cover
  }

  @objc private func hidePrivacyCover() {
    privacyCover?.removeFromSuperview()
    privacyCover = nil
  }

  // MARK: - Local storage hardening

  /// cfprefsd rewrites the preferences plist after a change, which can drop
  /// backup exclusion and file protection. Re-apply them whenever the app
  /// leaves the foreground.
  @objc private func rehardenStorageOnBackground() {
    _ = hardenExistingStoragePaths()
  }

  private func hardenExistingStoragePaths() -> Bool {
    let fileManager = FileManager.default
    guard let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first,
          let library = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first
    else {
      return false
    }

    // The legacy GetStorage files are deleted by the Dart cleanup before
    // this runs, so they are not hardening targets anymore.
    var targets: [URL] = [
      documents.appendingPathComponent("progress", isDirectory: true),
    ]
    if let bundleIdentifier = Bundle.main.bundleIdentifier {
      targets.append(
        library
          .appendingPathComponent("Preferences", isDirectory: true)
          .appendingPathComponent("\(bundleIdentifier).plist")
      )
    }

    var allSucceeded = true
    for target in targets {
      var isDirectory: ObjCBool = false
      guard fileManager.fileExists(atPath: target.path, isDirectory: &isDirectory) else {
        continue
      }
      do {
        if isDirectory.boolValue {
          try AppDelegate.protectRecursively(target)
        } else {
          try AppDelegate.protect(target)
        }
      } catch {
        allSucceeded = false
      }
    }
    return allSucceeded
  }

  private static func protect(_ url: URL) throws {
    var mutableURL = url
    var values = URLResourceValues()
    values.isExcludedFromBackup = true
    try mutableURL.setResourceValues(values)
    try FileManager.default.setAttributes(
      [.protectionKey: FileProtectionType.complete],
      ofItemAtPath: url.path
    )
  }

  private static func protectRecursively(_ url: URL) throws {
    try protect(url)
    var isDirectory: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory),
          isDirectory.boolValue,
          let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: nil
          )
    else {
      return
    }
    for case let child as URL in enumerator {
      try protect(child)
    }
  }
}
