import UIKit
import SpriteKit
import GameplayKit

class GameViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()

        if let view = self.view as! SKView? {
            // GameScene'i oluştur - landscape için boyut
            let scene = GameScene(size: CGSize(width: 1024, height: 768))
            scene.scaleMode = .aspectFill

            // Debug bilgilerini göster (geliştirme aşamasında)
            view.showsFPS = false
            view.showsNodeCount = false

            // Sahneyi göster
            view.presentScene(scene)

            view.ignoresSiblingOrder = true
        }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .landscape
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }
}
