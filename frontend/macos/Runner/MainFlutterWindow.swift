import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.title = "Atelier — Smart Wardrobe"

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()

    // Run after AppKit's state restoration so the atelier opens on a roomy canvas.
    self.minSize = NSSize(width: 900, height: 640)
    DispatchQueue.main.async {
      if self.frame.width < 1200 || self.frame.height < 760 {
        self.setContentSize(NSSize(width: 1360, height: 900))
        self.center()
      }
    }
  }
}
