import SpriteKit
import UIKit
import GameplayKit

class GameScene: SKScene {
    
    private struct HUDCard {
        let container: SKNode
        let background: SKShapeNode?
        let valueLabel: SKLabelNode
        let detailLabel: SKLabelNode
        let progressFill: SKSpriteNode?
    }
    
    // MARK: - Localization
    private let localizationManager = LocalizationManager.shared

    // MARK: - Properties
    private var gameState: GameState!

    // UI Containers
    private var boxContainer: SKNode!
    private var leftMoneyBoard: SKNode!
    private var rightMoneyBoard: SKNode!
    private var topBar: SKNode!
    private var bottomBar: SKNode!
    private var offerOverlay: SKNode?
    private var menuOverlay: SKNode?
    private var hudContainer: SKNode?
    private var hudBackgroundNode: SKShapeNode?
    private var hudCards: [String: HUDCard] = [:]
    private var instructionChip: SKShapeNode?

    // Labels
    private var titleLabel: SKLabelNode!
    private var instructionLabel: SKLabelNode!
    private var roundInfoLabel: SKLabelNode!
    private var playerBoxLabel: SKLabelNode!

    // Money board labels
    private var moneyLabels: [SKLabelNode] = []

    // Menu buttons
    private var menuButtons: [SKShapeNode] = []
    private var startButton: SKShapeNode?

    // Constants for LANDSCAPE layout - will be calculated responsively
    private var boxSize = CGSize(width: 60, height: 52)
    private var boxSpacing: CGFloat = 5
    private var moneyPanelWidth: CGFloat = 140
    private let topBarHeight: CGFloat = 50

    // Device/viewport helpers
    private var isPhoneDevice: Bool {
        return UIDevice.current.userInterfaceIdiom == .phone
    }
    
    private struct LayoutMetrics {
        enum HUDStyle {
            case compact
            case cards
        }
        
        let style: HUDStyle
        let hudCardSize: CGSize
        let hudPositions: [CGPoint]
        let hudContainerY: CGFloat
        let chipSize: CGSize
        let chipY: CGFloat
        let compactBackgroundSize: CGSize?
    }
    
    private func topBarBottomY() -> CGFloat {
        return (topBar?.position.y ?? size.height - 70) - topBarHeight / 2
    }
    
    private func visibleSceneSize() -> CGSize {
        guard let view = self.view else { return size }
        let viewSize = view.bounds.size
        // Convert view corners to scene coordinates to get the actually visible rect under aspectFill
        let bottomLeft = convertPoint(fromView: CGPoint(x: 0, y: viewSize.height))
        let topRight = convertPoint(fromView: CGPoint(x: viewSize.width, y: 0))
        return CGSize(width: abs(topRight.x - bottomLeft.x), height: abs(topRight.y - bottomLeft.y))
    }
    
    private func calculateLayoutMetrics() -> LayoutMetrics {
        let chipWidth = min(size.width * 0.72, isPhoneDevice ? 260 : 420)
        let chipHeight: CGFloat = isPhoneDevice ? 34 : 48
        let chipSize = CGSize(width: chipWidth, height: chipHeight)
        let topBottom = topBarBottomY()
        let hudGapTop: CGFloat = isPhoneDevice ? 4 : 12
        let chipGap: CGFloat = isPhoneDevice ? 8 : 14
        
        if isPhoneDevice {
            let rawAvailable = size.width - (moneyPanelWidth * 2) - 80
            let minWidth: CGFloat = 200
            let maxWidth: CGFloat = 420
            let backgroundWidth: CGFloat
            if rawAvailable <= 0 {
                backgroundWidth = minWidth
            } else if rawAvailable < minWidth {
                backgroundWidth = rawAvailable
            } else {
                backgroundWidth = min(rawAvailable, maxWidth)
            }
            let backgroundHeight: CGFloat = 54
            let columnWidth = backgroundWidth / 3
            let positions = [
                CGPoint(x: -backgroundWidth / 2 + columnWidth * 0.5, y: 0),
                CGPoint(x: -backgroundWidth / 2 + columnWidth * 1.5, y: 0),
                CGPoint(x: -backgroundWidth / 2 + columnWidth * 2.5, y: 0)
            ]
            
            let containerY = topBottom - hudGapTop - backgroundHeight / 2
            let chipY = containerY - backgroundHeight / 2 - chipGap - chipHeight / 2
            
            return LayoutMetrics(
                style: .compact,
                hudCardSize: CGSize(width: columnWidth, height: backgroundHeight),
                hudPositions: positions,
                hudContainerY: containerY,
                chipSize: chipSize,
                chipY: chipY,
                compactBackgroundSize: CGSize(width: backgroundWidth, height: backgroundHeight)
            )
        } else {
            let cardSize = CGSize(width: 200, height: 110)
            let spacing: CGFloat = 20
            let totalWidth = CGFloat(3) * cardSize.width + CGFloat(2) * spacing
            let startX = -totalWidth / 2 + cardSize.width / 2
            let positions = [
                CGPoint(x: startX, y: 0),
                CGPoint(x: startX + cardSize.width + spacing, y: 0),
                CGPoint(x: startX + 2 * (cardSize.width + spacing), y: 0)
            ]
            let containerY = topBottom - hudGapTop - cardSize.height / 2
            let chipY = containerY - cardSize.height / 2 - chipGap - chipHeight / 2
            
            return LayoutMetrics(
                style: .cards,
                hudCardSize: cardSize,
                hudPositions: positions,
                hudContainerY: containerY,
                chipSize: chipSize,
                chipY: chipY,
                compactBackgroundSize: nil
            )
        }
    }

    // MARK: - Modern UI Helpers
    private func createLinearGradientSprite(size: CGSize, startColor: SKColor, endColor: SKColor, isHorizontal: Bool = false) -> SKSpriteNode {
        let scale = UIScreen.main.scale
        let pixelSize = CGSize(width: max(1, size.width), height: max(1, size.height))
        UIGraphicsBeginImageContextWithOptions(pixelSize, false, scale)
        guard let ctx = UIGraphicsGetCurrentContext() else {
            UIGraphicsEndImageContext()
            return SKSpriteNode(color: startColor, size: size)
        }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let colors = [startColor.cgColor, endColor.cgColor] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        if let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: locations) {
            let startPoint = CGPoint(x: 0, y: 0)
            let endPoint = isHorizontal ? CGPoint(x: pixelSize.width, y: 0) : CGPoint(x: 0, y: pixelSize.height)
            ctx.drawLinearGradient(gradient, start: startPoint, end: endPoint, options: [])
        }
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        if let image = image {
            let texture = SKTexture(image: image)
            return SKSpriteNode(texture: texture, size: size)
        } else {
            return SKSpriteNode(color: startColor, size: size)
        }
    }

    private func createNeonTitleNode(text: String, fontSize: CGFloat) -> SKNode {
        // Mask label
        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.text = text
        label.fontSize = fontSize
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.fontColor = .white

        // Gradient fill via crop node
        let textSize = CGSize(width: max(label.frame.width + 8, fontSize * 4), height: max(label.frame.height + 8, fontSize * 1.2))
        let gradient = createLinearGradientSprite(
            size: textSize,
            startColor: SKColor(red: 1.0, green: 0.7, blue: 0.2, alpha: 1.0),
            endColor: SKColor(red: 0.9, green: 0.2, blue: 0.9, alpha: 1.0),
            isHorizontal: true
        )
        let crop = SKCropNode()
        crop.maskNode = label.copy() as? SKNode
        crop.addChild(gradient)

        let container = SKNode()
        container.addChild(crop)

        // Soft outer glow
        let glow = SKShapeNode(rectOf: CGSize(width: textSize.width + 40, height: textSize.height + 18), cornerRadius: 12)
        glow.fillColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 0.06)
        glow.strokeColor = .clear
        glow.zPosition = -1
        container.addChild(glow)

        return container
    }

    private func createGlassCard(size: CGSize) -> SKNode {
        let group = SKNode()
        let bg = SKShapeNode(rectOf: size, cornerRadius: 16)
        bg.fillColor = SKColor(white: 1.0, alpha: 0.08)
        bg.strokeColor = SKColor(white: 1.0, alpha: 0.25)
        bg.lineWidth = 1.0
        group.addChild(bg)

        // Top highlight
        let highlight = SKShapeNode(rectOf: CGSize(width: size.width - 20, height: 1), cornerRadius: 0.5)
        highlight.position = CGPoint(x: 0, y: size.height/2 - 8)
        highlight.fillColor = SKColor(white: 1.0, alpha: 0.25)
        highlight.strokeColor = .clear
        group.addChild(highlight)

        // Subtle noise overlay (simulated with low-alpha white)
        let noise = SKShapeNode(rectOf: size, cornerRadius: 16)
        noise.fillColor = SKColor(white: 1.0, alpha: 0.02)
        noise.strokeColor = .clear
        noise.zPosition = 1
        group.addChild(noise)

        return group
    }

    private func createModernMenuButton(title: String, emoji: String, name: String, size: CGSize) -> SKShapeNode {
        let isIPhone = isPhoneDevice
        let cornerRadius: CGFloat = isIPhone ? 16 : 20
        
        // Hit area (also used for animations)
        let container = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        container.fillColor = .clear
        container.strokeColor = .clear
        container.name = name
        container.zPosition = 20

        // Gradient background masked to rounded rect
        let gradient = createLinearGradientSprite(
            size: size,
            startColor: SKColor(red: 0.15, green: 0.55, blue: 1.0, alpha: 1.0),
            endColor: SKColor(red: 0.65, green: 0.3, blue: 0.95, alpha: 1.0),
            isHorizontal: true
        )
        let mask = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        mask.fillColor = .white
        mask.strokeColor = .clear
        let crop = SKCropNode()
        crop.maskNode = mask
        crop.name = name
        crop.addChild(gradient)
        container.addChild(crop)

        // Border
        let border = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        border.strokeColor = SKColor(white: 1.0, alpha: 0.35)
        border.lineWidth = isIPhone ? 1.0 : 1.2
        border.fillColor = .clear
        border.zPosition = 1
        container.addChild(border)

        // Shadow
        let shadow = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        shadow.position = CGPoint(x: 0, y: -2)
        shadow.fillColor = SKColor.black.withAlphaComponent(0.18)
        shadow.strokeColor = .clear
        shadow.setScale(0.995)
        shadow.zPosition = -1
        container.addChild(shadow)

        // Emoji/icon
        let icon = SKLabelNode(fontNamed: "AvenirNext-Bold")
        icon.text = emoji
        icon.fontSize = isIPhone ? 18 : 22
        icon.verticalAlignmentMode = .center
        icon.horizontalAlignmentMode = .left
        icon.position = CGPoint(x: -size.width/2 + 16, y: 0)
        icon.fontColor = .white
        icon.name = name
        container.addChild(icon)

        // Title label
        let label = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        label.text = title
        label.fontSize = isIPhone ? 16 : 20
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.name = name
        container.addChild(label)

        // Subtle breathing animation
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.02, duration: 1.2),
            SKAction.scale(to: 1.0, duration: 1.2)
        ])
        container.run(SKAction.repeatForever(pulse))

        return container
    }

    private func addBokehBackground(to node: SKNode, count: Int) {
        let visible = visibleSceneSize()
        for _ in 0..<count {
            let radius: CGFloat = CGFloat(Int.random(in: 6...14))
            let circle = SKShapeNode(circleOfRadius: radius)
            circle.fillColor = SKColor(white: 1.0, alpha: 0.08)
            circle.strokeColor = .clear
            let x = CGFloat.random(in: (size.width - visible.width)/2 ... (size.width + visible.width)/2)
            let y = CGFloat.random(in: (size.height - visible.height)/2 ... (size.height + visible.height)/2)
            circle.position = CGPoint(x: x, y: y)
            circle.zPosition = 0.5
            node.addChild(circle)

            let dy: CGFloat = CGFloat.random(in: 8...18)
            let duration = TimeInterval.random(in: 3.0...5.5)
            let move = SKAction.sequence([
                SKAction.moveBy(x: 0, y: dy, duration: duration),
                SKAction.moveBy(x: 0, y: -dy, duration: duration)
            ])
            circle.run(SKAction.repeatForever(move))
        }
    }

    // MARK: - Lifecycle
    override func didMove(to view: SKView) {
        calculateResponsiveSizes()
        setupBackground()
        setupGameState()
        setupUI()
        
        // Listen for language change notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(languageChanged),
            name: .languageChanged,
            object: nil
        )
        
        // Listen for theme change notifications
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(themeChanged),
            name: .themeChanged,
            object: nil
        )
        
        showMainMenu()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    @objc private func languageChanged() {
        // Refresh the current scene to update all text
        if menuOverlay != nil {
            hideMainMenu()
            showMainMenu()
        }
        setupHUD()
        updateInstructionChipLayout()
        updateHUD(animated: false)
    }
    
    @objc private func themeChanged() {
        // Apply the new theme to the current scene
        applyThemeToCurrentScene()
    }

    private func calculateResponsiveSizes() {
        // Ekran boyutuna göre dinamik hesaplama
        let screenWidth = size.width
        let screenHeight = size.height

        print("📱 Screen size: \(screenWidth) x \(screenHeight)")

        // Para panellerinin genişliğini ekran boyutuna göre belirle - daha küçük
        if screenWidth < 750 {  // iPhone boyutu
            moneyPanelWidth = 95
            boxSpacing = 3
        } else if screenWidth < 900 {
            moneyPanelWidth = 110
            boxSpacing = 4
        } else if screenWidth < 1100 {
            moneyPanelWidth = 130
            boxSpacing = 5
        } else {
            moneyPanelWidth = 150
            boxSpacing = 6
        }

        // Para panelleri için boşluk - daha fazla margin
        let panelSideMargin: CGFloat = 15

        // Merkez alan genişliği hesapla (iki panel arasındaki alan)
        let availableWidthForBoxes = screenWidth - (moneyPanelWidth * 2) - (panelSideMargin * 4)

        // Kutu boyutunu hesapla - en geniş sıra 5 kutu
        let maxBoxesPerRow: CGFloat = 5
        let totalSpacing = boxSpacing * (maxBoxesPerRow - 1)
        let calculatedBoxWidth = (availableWidthForBoxes - totalSpacing) / maxBoxesPerRow

        // Boyutları sınırla - daha küçük maksimum boyut
        let maxBoxWidth = min(calculatedBoxWidth, 65)
        let finalBoxWidth = max(maxBoxWidth, 45) // Minimum 45px

        // Kutu yüksekliği genişliğe göre
        let boxHeight = finalBoxWidth * 0.86
        boxSize = CGSize(width: finalBoxWidth, height: boxHeight)

        print("📦 Box size: \(boxSize.width) x \(boxSize.height), Panel width: \(moneyPanelWidth)")
    }

    private func setupBackground() {
        // Use current theme for background
        let theme = ThemeManager.shared.currentTheme
        let background = SKSpriteNode(color: theme.backgroundColor, size: size)
        background.position = CGPoint(x: size.width / 2, y: size.height / 2)
        background.zPosition = -10
        addChild(background)

        // Merkezi hafif aydınlatma efekti - kaldırıldı
        // let lightSpot = SKShapeNode(circleOfRadius: 300)
        // lightSpot.position = CGPoint(x: size.width / 2, y: size.height / 2)
        // lightSpot.fillColor = SKColor(red: 0.15, green: 0.12, blue: 0.08, alpha: 0.4)
        // lightSpot.strokeColor = .clear
        // lightSpot.zPosition = -9
        // lightSpot.isUserInteractionEnabled = false
        // addChild(lightSpot)
    }

    private func setupGameState() {
        gameState = GameState()
    }

    private func setupUI() {
        setupTopBar()
        setupBottomBar()
        setupHUD()
        updateInstructionChipLayout()
        setupBoxContainer()
        setupMoneyBoards()
        updateHUD(animated: false)
    }

    private func setupTopBar() {
        topBar = SKNode()
        topBar.position = CGPoint(x: 0, y: size.height - 70)
        topBar.zPosition = -5
        addChild(topBar)

        // Use current theme for top bar
        let theme = ThemeManager.shared.currentTheme
        
        // Ana başlık kutusu - daha küçük boyut ve belirgin çerçeve
        let titleBackground = SKShapeNode(rectOf: CGSize(width: 420, height: 50), cornerRadius: 10)
        titleBackground.position = CGPoint(x: size.width / 2, y: 0)
        titleBackground.fillColor = theme.topBarColor
        titleBackground.strokeColor = SKColor(red: 0.2, green: 0.15, blue: 0.05, alpha: 1.0)
        titleBackground.lineWidth = 5
        titleBackground.isUserInteractionEnabled = false
        topBar.addChild(titleBackground)

        // "HER HALÜKARDA" metni - daha küçük
        let topText = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        topText.fontSize = 16
        topText.fontColor = .black
        topText.position = CGPoint(x: size.width / 2, y: 7)
        topText.text = "her_halukarda".localized
        topText.verticalAlignmentMode = .center
        topText.isUserInteractionEnabled = false
        topBar.addChild(topText)

        // "VARIM" metni - daha küçük ve beyaz kutu içinde, belirgin çerçeve
        let varimBox = SKShapeNode(rectOf: CGSize(width: 105, height: 28), cornerRadius: 6)
        varimBox.position = CGPoint(x: size.width / 2 + 160, y: 0)
        varimBox.fillColor = .white
        varimBox.strokeColor = SKColor(red: 0.2, green: 0.15, blue: 0.05, alpha: 1.0)
        varimBox.lineWidth = 4
        varimBox.isUserInteractionEnabled = false
        topBar.addChild(varimBox)

        titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = 20
        titleLabel.fontColor = .black
        titleLabel.position = CGPoint(x: 0, y: -5)
        titleLabel.text = "varim".localized
        titleLabel.verticalAlignmentMode = .center
        titleLabel.isUserInteractionEnabled = false
        varimBox.addChild(titleLabel)
    }

    private func setupBottomBar() {
        bottomBar = SKNode()
        bottomBar.position = CGPoint(x: 0, y: 50)
        bottomBar.zPosition = -5
        addChild(bottomBar)

        // Use current theme for bottom bar
        let theme = ThemeManager.shared.currentTheme
        
        // Alt bilgi kutusu - daha kompakt ve belirgin çerçeve
        let infoBox = SKShapeNode(rectOf: CGSize(width: 620, height: 85), cornerRadius: 12)
        infoBox.position = CGPoint(x: size.width / 2, y: 0)
        infoBox.fillColor = theme.bottomBarColor
        infoBox.strokeColor = theme.accentColor
        infoBox.lineWidth = 5
        infoBox.isUserInteractionEnabled = false
        bottomBar.addChild(infoBox)

        // Kutu simgesi kutusu (sol tarafta) - "KUTUN" yazısı ve soru işareti - daha küçük
        let boxIconContainer = SKShapeNode(rectOf: CGSize(width: 75, height: 65), cornerRadius: 8)
        boxIconContainer.position = CGPoint(x: size.width / 2 - 260, y: 0)
        boxIconContainer.fillColor = SKColor(red: 0.25, green: 0.25, blue: 0.25, alpha: 1.0)
        boxIconContainer.strokeColor = SKColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        boxIconContainer.lineWidth = 3
        boxIconContainer.isUserInteractionEnabled = false
        bottomBar.addChild(boxIconContainer)

        let kutunLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        kutunLabel.fontSize = 12
        kutunLabel.fontColor = .white
        kutunLabel.text = "kutun".localized
        kutunLabel.position = CGPoint(x: 0, y: 15)
        kutunLabel.verticalAlignmentMode = .center
        kutunLabel.isUserInteractionEnabled = false
        boxIconContainer.addChild(kutunLabel)

        playerBoxLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        playerBoxLabel.fontSize = 34
        playerBoxLabel.fontColor = .white
        playerBoxLabel.text = "?"
        playerBoxLabel.position = CGPoint(x: 0, y: -10)
        playerBoxLabel.verticalAlignmentMode = .center
        playerBoxLabel.isUserInteractionEnabled = false
        boxIconContainer.addChild(playerBoxLabel)

        // Bilgi metni - daha küçük
        roundInfoLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        roundInfoLabel.fontSize = 15
        roundInfoLabel.fontColor = .white
        roundInfoLabel.position = CGPoint(x: size.width / 2, y: -6)
        roundInfoLabel.text = "welcome_message".localized
        roundInfoLabel.verticalAlignmentMode = .center
        roundInfoLabel.horizontalAlignmentMode = .center
        roundInfoLabel.isUserInteractionEnabled = false
        bottomBar.addChild(roundInfoLabel)

        // İkinci satır - daha küçük
        let secondLineLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        secondLineLabel.fontSize = 15
        secondLineLabel.fontColor = .white
        secondLineLabel.position = CGPoint(x: size.width / 2, y: -24)
        secondLineLabel.text = "select_box_message".localized
        secondLineLabel.verticalAlignmentMode = .center
        secondLineLabel.horizontalAlignmentMode = .center
        secondLineLabel.isUserInteractionEnabled = false
        secondLineLabel.name = "secondLineLabel"
        bottomBar.addChild(secondLineLabel)

        // Talimat çipi - üst tarafta cam görünümlü mini panel
        let metrics = calculateLayoutMetrics()
        let chip = SKShapeNode(rectOf: metrics.chipSize, cornerRadius: metrics.chipSize.height / 2)
        chip.position = CGPoint(x: size.width / 2, y: metrics.chipY)
        chip.fillColor = theme.accentColor.withAlphaComponent(0.18)
        chip.strokeColor = theme.accentColor.withAlphaComponent(0.45)
        chip.lineWidth = isPhoneDevice ? 1.2 : 1.6
        chip.isUserInteractionEnabled = false
        chip.zPosition = -4
        addChild(chip)
        instructionChip = chip

        instructionLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        instructionLabel.fontSize = isPhoneDevice ? 13 : 18
        instructionLabel.fontColor = .white
        instructionLabel.position = .zero
        instructionLabel.text = ""
        instructionLabel.zPosition = 1
        instructionLabel.isUserInteractionEnabled = false
        instructionLabel.verticalAlignmentMode = .center
        instructionLabel.horizontalAlignmentMode = .center
        chip.addChild(instructionLabel)
    }

    private func setupBoxContainer() {
        boxContainer = SKNode()
        let verticalOffset: CGFloat = isPhoneDevice ? -10 : 20
        boxContainer.position = CGPoint(x: size.width / 2, y: size.height / 2 + verticalOffset)
        boxContainer.zPosition = 10
        addChild(boxContainer)
    }

    private func setupMoneyBoards() {
        // Sol panel (küçük değerler) - yatay olarak kutulara yaklaştır (sağa kaydır)
        leftMoneyBoard = SKNode()
        let leftPanelX = size.width < 750 ? 65 + moneyPanelWidth / 2 : 80 + moneyPanelWidth / 2
        let panelY = size.width < 750 ? size.height / 2 + 140 : size.height / 2 + 170
        leftMoneyBoard.position = CGPoint(x: leftPanelX, y: panelY)
        leftMoneyBoard.zPosition = -5
        addChild(leftMoneyBoard)

        // Sağ panel (büyük değerler) - yatay olarak kutulara yaklaştır (sola kaydır)
        rightMoneyBoard = SKNode()
        let rightPanelX = size.width < 750 ? size.width - 65 - moneyPanelWidth / 2 : size.width - 80 - moneyPanelWidth / 2
        rightMoneyBoard.position = CGPoint(x: rightPanelX, y: panelY)
        rightMoneyBoard.zPosition = -5
        addChild(rightMoneyBoard)

        createMoneyLabels()
    }

    private func createMoneyLabels() {
        let allValues = GameState.moneyValues
        let halfCount = allValues.count / 2
        
        // Use current theme for money panels
        let theme = ThemeManager.shared.currentTheme

        // Sol taraf - küçük değerler (mavi kutular, daha parlak) - daha küçük boyutlar
        let boxHeight: CGFloat = size.width < 750 ? 24 : 28
        let boxSpacing: CGFloat = size.width < 750 ? 2 : 3
        let fontSize: CGFloat = size.width < 750 ? 13 : 15

        for (index, value) in allValues[0..<halfCount].enumerated() {
            let container = SKShapeNode(rectOf: CGSize(width: moneyPanelWidth, height: boxHeight), cornerRadius: 5)
            container.position = CGPoint(x: 0, y: CGFloat(-index) * (boxHeight + boxSpacing))
            container.fillColor = theme.moneyPanelColor
            container.strokeColor = SKColor(red: 0.1, green: 0.2, blue: 0.35, alpha: 1.0)
            container.lineWidth = 3
            container.isUserInteractionEnabled = false
            leftMoneyBoard.addChild(container)

            let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
            label.fontSize = fontSize
            label.fontColor = .black
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            label.position = CGPoint(x: 0, y: 0)
            label.text = MoneyValue.formatMoney(value)
            label.name = "money_\(value)"
            label.isUserInteractionEnabled = false
            container.addChild(label)
            moneyLabels.append(label)
        }

        // Sağ taraf - büyük değerler (sarı ve turuncu/kırmızı kutular)
        for (index, value) in allValues[halfCount...].enumerated() {
            let container = SKShapeNode(rectOf: CGSize(width: moneyPanelWidth, height: boxHeight), cornerRadius: 5)
            container.position = CGPoint(x: 0, y: CGFloat(-index) * (boxHeight + boxSpacing))

            // Use theme color for money panels
            container.fillColor = theme.moneyPanelColor
            
            // Renk: ₺100K'ya kadar sarı (index 6'ya kadar), sonrası turuncu/kırmızı
            // halfCount = 13, yani sağ tarafta 13 değer var
            // İlk 7 değer: ₺1K, ₺2.5K, ₺5K, ₺10K, ₺25K, ₺50K, ₺75K (sarı)
            // Son 6 değer: ₺100K, ₺250K, ₺500K, ₺750K, ₺1M, ₺2M (turuncu/kırmızı)
            if index < 7 {
                container.strokeColor = SKColor(red: 0.3, green: 0.25, blue: 0.1, alpha: 1.0)
            } else {
                container.strokeColor = SKColor(red: 0.3, green: 0.1, blue: 0.05, alpha: 1.0)
            }
            container.lineWidth = 3
            container.isUserInteractionEnabled = false
            rightMoneyBoard.addChild(container)

            let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
            label.fontSize = fontSize
            label.fontColor = .black
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            label.position = CGPoint(x: 0, y: 0)
            label.text = MoneyValue.formatMoney(value)
            label.name = "money_\(value)"
            label.isUserInteractionEnabled = false
            container.addChild(label)
            moneyLabels.append(label)
        }
    }

    // MARK: - Modern HUD
    private func setupHUD() {
        let metrics = calculateLayoutMetrics()
        
        hudContainer?.removeFromParent()
        hudContainer = SKNode()
        hudContainer?.zPosition = 15
        hudContainer?.position = CGPoint(x: size.width / 2, y: metrics.hudContainerY)
        if let hudContainer = hudContainer {
            addChild(hudContainer)
        }
        
        hudCards.removeAll()
        let theme = ThemeManager.shared.currentTheme
        
        let configs: [(id: String, title: String, icon: String)] = [
            ("round", "hud_round_title".localized, "🏁"),
            ("progress", "hud_progress_title".localized, "📦"),
            ("bank", "hud_bank_title".localized, "💰")
        ]
        
        for (index, config) in configs.enumerated() {
            guard index < metrics.hudPositions.count else { break }
            let card = createHUDCard(
                id: config.id,
                title: config.title,
                icon: config.icon,
                size: metrics.hudCardSize,
                accentColor: theme.accentColor,
                style: metrics.style
            )
            card.container.position = metrics.hudPositions[index]
            hudContainer?.addChild(card.container)
            hudCards[config.id] = card
        }
    }
    
    private func updateInstructionChipLayout() {
        let metrics = calculateLayoutMetrics()
        guard let chip = instructionChip else { return }
        chip.position = CGPoint(x: size.width / 2, y: metrics.chipY)
        let path = CGPath(
            roundedRect: CGRect(
                x: -metrics.chipSize.width / 2,
                y: -metrics.chipSize.height / 2,
                width: metrics.chipSize.width,
                height: metrics.chipSize.height
            ),
            cornerWidth: metrics.chipSize.height / 2,
            cornerHeight: metrics.chipSize.height / 2,
            transform: nil
        )
        chip.path = path
    }
    
    private func createHUDCard(id: String, title: String, icon: String, size: CGSize, accentColor: SKColor, style: LayoutMetrics.HUDStyle) -> HUDCard {
        let container = SKNode()
        container.alpha = 0
        container.zPosition = 1
        
        var backgroundShape: SKShapeNode?
        if style == .cards {
            let background = SKShapeNode(rectOf: size, cornerRadius: 18)
            background.fillColor = SKColor(white: 1.0, alpha: 0.08)
            background.strokeColor = accentColor.withAlphaComponent(0.35)
            background.lineWidth = isPhoneDevice ? 1.2 : 1.6
            background.isUserInteractionEnabled = false
            container.addChild(background)
            backgroundShape = background
        }
        
        let iconLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        iconLabel.text = icon
        iconLabel.fontSize = style == .compact ? 16 : (isPhoneDevice ? 18 : 22)
        iconLabel.horizontalAlignmentMode = style == .compact ? .center : .left
        iconLabel.verticalAlignmentMode = .center
        let iconY = style == .compact ? size.height / 2 - 12 : size.height / 2 - 24
        let iconX: CGFloat = style == .compact ? 0 : -size.width / 2 + 14
        iconLabel.position = CGPoint(x: iconX, y: iconY)
        iconLabel.fontColor = .white
        container.addChild(iconLabel)
        
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        titleLabel.text = title.uppercased()
        titleLabel.fontSize = style == .compact ? 10 : (isPhoneDevice ? 11 : 13)
        titleLabel.fontColor = SKColor(white: 1.0, alpha: 0.7)
        titleLabel.horizontalAlignmentMode = style == .compact ? .center : .left
        titleLabel.verticalAlignmentMode = .center
        let titleY = style == .compact ? iconLabel.position.y - 12 : iconLabel.position.y - 20
        let titleX: CGFloat = style == .compact ? 0 : -size.width / 2 + 14
        titleLabel.position = CGPoint(x: titleX, y: titleY)
        container.addChild(titleLabel)
        
        let valueLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        valueLabel.fontSize = style == .compact ? 20 : (isPhoneDevice ? 24 : 30)
        valueLabel.fontColor = .white
        valueLabel.text = "--"
        valueLabel.horizontalAlignmentMode = style == .compact ? .center : .left
        valueLabel.verticalAlignmentMode = .center
        let valueX: CGFloat = style == .compact ? 0 : -size.width / 2 + 14
        let valueY: CGFloat = style == .compact ? 0 : 4
        valueLabel.position = CGPoint(x: valueX, y: valueY)
        container.addChild(valueLabel)
        
        let detailLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        detailLabel.fontSize = style == .compact ? 10 : (isPhoneDevice ? 11 : 13)
        detailLabel.fontColor = SKColor(white: 1.0, alpha: 0.7)
        detailLabel.text = ""
        detailLabel.horizontalAlignmentMode = style == .compact ? .center : .left
        detailLabel.verticalAlignmentMode = .center
        let detailY: CGFloat = style == .compact ? -size.height / 2 + 14 : -size.height / 2 + 26
        let detailX: CGFloat = style == .compact ? 0 : -size.width / 2 + 14
        detailLabel.position = CGPoint(x: detailX, y: detailY)
        container.addChild(detailLabel)
        
        var progressFill: SKSpriteNode?
        if id == "progress" {
            let barWidth = style == .compact ? size.width - 30 : size.width - 28
            let barHeight: CGFloat = 5
            let barBackground = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: barHeight / 2)
            barBackground.fillColor = SKColor(white: 1.0, alpha: 0.2)
            barBackground.strokeColor = .clear
            let barY: CGFloat = style == .compact ? detailY - 10 : -size.height / 2 + 12
            barBackground.position = CGPoint(x: 0, y: barY)
            container.addChild(barBackground)
            
            let fill = SKSpriteNode(color: accentColor, size: CGSize(width: barWidth, height: barHeight))
            fill.anchorPoint = CGPoint(x: 0, y: 0.5)
            fill.position = CGPoint(x: -barWidth / 2, y: barY)
            fill.xScale = 0
            fill.alpha = 0.9
            container.addChild(fill)
            progressFill = fill
        }
        
        let fadeIn = SKAction.sequence([
            SKAction.wait(forDuration: Double.random(in: 0...0.1)),
            SKAction.fadeIn(withDuration: 0.3)
        ])
        container.run(fadeIn)
        
        return HUDCard(
            container: container,
            background: backgroundShape,
            valueLabel: valueLabel,
            detailLabel: detailLabel,
            progressFill: progressFill
        )
    }
    
    private func updateHUD(animated: Bool) {
        guard gameState != nil else { return }
        updateRoundHUD(animated: animated)
        updateProgressHUD(animated: animated)
        updateBankHUD(animated: animated)
    }
    
    private func updateRoundHUD(animated: Bool) {
        guard let card = hudCards["round"] else { return }
        let currentRound = max(gameState.currentRound, 0)
        let totalRounds = GameState.boxesPerRound.count
        let valueText = currentRound > 0 ? "\(currentRound)/\(totalRounds)" : "--"
        let detailText = "hud_round_detail".localized(arguments: totalRounds)
        animateHUDLabel(card.valueLabel, to: valueText, animated: animated)
        animateHUDLabel(card.detailLabel, to: detailText, animated: animated)
    }
    
    private func updateProgressHUD(animated: Bool) {
        guard let card = hudCards["progress"] else { return }
        if gameState.boxesToOpenThisRound == 0 {
            animateHUDLabel(card.valueLabel, to: "--", animated: animated)
            animateHUDLabel(card.detailLabel, to: "hud_progress_waiting".localized, animated: animated)
            updateProgressFill(for: card, ratio: 0, animated: animated)
            return
        }
        
        let opened = gameState.boxesOpenedInCurrentRound
        let total = gameState.boxesToOpenThisRound
        let remaining = max(total - opened, 0)
        let ratio = total == 0 ? 0 : CGFloat(opened) / CGFloat(total)
        animateHUDLabel(card.valueLabel, to: "\(opened)/\(total)", animated: animated)
        animateHUDLabel(card.detailLabel, to: "hud_progress_remaining".localized(arguments: remaining), animated: animated)
        updateProgressFill(for: card, ratio: ratio, animated: animated)
    }
    
    private func updateBankHUD(animated: Bool) {
        guard let card = hudCards["bank"] else { return }
        if gameState.lastBankOffer > 0 {
            animateHUDLabel(card.valueLabel, to: MoneyValue.formatMoney(gameState.lastBankOffer), animated: animated)
            animateHUDLabel(card.detailLabel, to: "hud_bank_last".localized, animated: animated)
        } else {
            animateHUDLabel(card.valueLabel, to: "--", animated: animated)
            animateHUDLabel(card.detailLabel, to: "hud_bank_waiting".localized, animated: animated)
        }
    }
    
    private func animateHUDLabel(_ label: SKLabelNode, to newText: String, animated: Bool) {
        guard label.text != newText else { return }
        if animated {
            let fadeOut = SKAction.fadeAlpha(to: 0, duration: 0.12)
            let fadeIn = SKAction.fadeAlpha(to: 1, duration: 0.12)
            let update = SKAction.run { label.text = newText }
            label.run(SKAction.sequence([fadeOut, update, fadeIn]))
        } else {
            label.text = newText
        }
    }
    
    private func updateProgressFill(for card: HUDCard, ratio: CGFloat, animated: Bool) {
        guard let fill = card.progressFill else { return }
        let clamped = max(0, min(1, ratio))
        if animated {
            let action = SKAction.scaleX(to: clamped, duration: 0.25)
            action.timingMode = .easeOut
            fill.run(action)
        } else {
            fill.xScale = clamped
        }
    }
    
    private func updateHUDTheme(_ theme: Theme) {
        for (id, card) in hudCards {
            card.background?.strokeColor = theme.accentColor.withAlphaComponent(0.35)
            if id == "progress" {
                card.progressFill?.color = theme.accentColor
            }
        }
        hudBackgroundNode?.strokeColor = theme.accentColor.withAlphaComponent(0.25)
    }

    // MARK: - Main Menu
    private func showMainMenu() {
        // Menu overlay oluştur
        menuOverlay = SKNode()
        menuOverlay!.zPosition = 100
        addChild(menuOverlay!)

        // Modern gradient arka plan
        let bgGradient = createLinearGradientSprite(
            size: size,
            startColor: SKColor(red: 0.03, green: 0.06, blue: 0.12, alpha: 1.0),
            endColor: SKColor(red: 0.08, green: 0.02, blue: 0.15, alpha: 1.0),
            isHorizontal: false
        )
        bgGradient.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bgGradient.zPosition = 0
        menuOverlay!.addChild(bgGradient)

        // Ambient glow effect
        let glowCircle = SKShapeNode(circleOfRadius: 180)
        glowCircle.fillColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 0.08)
        glowCircle.strokeColor = .clear
        glowCircle.position = CGPoint(x: size.width / 2, y: size.height - 100)
        glowCircle.zPosition = 1
        menuOverlay!.addChild(glowCircle)

        // Glow pulse
        let glowPulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 2.0),
            SKAction.scale(to: 0.9, duration: 2.0)
        ])
        glowCircle.run(SKAction.repeatForever(glowPulse))

        // iPhone detection - gerçek cihaz türüne göre
        let isIPhone = isPhoneDevice

        // Oyun başlığı - Neon gradient
        let visible = visibleSceneSize()
        let titleNode = createNeonTitleNode(text: "game_title".localized, fontSize: isIPhone ? 34 : 48)
        titleNode.position = CGPoint(x: size.width / 2, y: (size.height + visible.height)/2 - (isIPhone ? 44 : 90))
        titleNode.zPosition = 10
        menuOverlay!.addChild(titleNode)

        // Alt başlık - iPhone için daha küçük ama okunaklı
        let subtitle = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        subtitle.fontSize = isIPhone ? 14 : 18
        subtitle.fontColor = SKColor(white: 1.0, alpha: 0.8)
        subtitle.text = "game_subtitle".localized
        subtitle.position = CGPoint(x: size.width / 2, y: titleNode.position.y - (isIPhone ? 22 : 30))
        subtitle.zPosition = 10
        subtitle.verticalAlignmentMode = .center
        subtitle.horizontalAlignmentMode = .center
        menuOverlay!.addChild(subtitle)

        // Menü butonları - cam kart içinde gradient butonlar
        let cardWidth: CGFloat = isIPhone ? min(visible.width * 0.86, 420) : min(visible.width * 0.6, 520)
        let cardHeight: CGFloat = isIPhone ? min(visible.height * 0.62, 360) : min(visible.height * 0.6, 520)
        let card = createGlassCard(size: CGSize(width: cardWidth, height: cardHeight))
        card.position = CGPoint(x: size.width / 2, y: (size.height - visible.height)/2 + visible.height/2 - (isIPhone ? 12 : 20))
        card.zPosition = 5
        menuOverlay!.addChild(card)

        let items: [(String, String, String)] = [
            ("🕹", "new_game".localized, "newGameButton"),
            ("⚙️", "settings".localized, "settingsButton"),
            ("🎨", "themes".localized, "themesButton"),
            ("🌐", "language".localized, "languageButton"),
            ("ℹ️", "about".localized, "aboutButton"),
            ("🚪", "exit".localized, "exitButton")
        ]
        let buttonWidth = cardWidth - (isIPhone ? 28 : 40)
        let buttonHeight: CGFloat = isIPhone ? 44 : 54
        let spacing: CGFloat = isIPhone ? 14 : 18
        let contentTop = cardHeight/2 - (isIPhone ? 32 : 40)
        for (index, tuple) in items.enumerated() {
            let (emoji, title, name) = tuple
            let y = contentTop - CGFloat(index) * (buttonHeight + spacing)
            let modern = createModernMenuButton(title: title, emoji: emoji, name: name, size: CGSize(width: buttonWidth, height: buttonHeight))
            modern.position = CGPoint(x: 0, y: y)
            menuButtons.append(modern)
            card.addChild(modern)
        }

        // Başlık animasyonu - daha smooth
        (titleNode).alpha = 0
        subtitle.alpha = 0
        let fadeInTitle = SKAction.fadeIn(withDuration: 0.8)
        let titleScale = SKAction.sequence([
            SKAction.scale(to: 1.15, duration: 0.4),
            SKAction.scale(to: 1.0, duration: 0.3)
        ])
        (titleNode).run(SKAction.group([fadeInTitle, titleScale]))
        subtitle.run(SKAction.sequence([SKAction.wait(forDuration: 0.2), fadeInTitle]))

        // Butonları sırayla göster - daha hızlı
        for (index, button) in menuButtons.enumerated() {
            button.alpha = 0
            button.setScale(0.85)
            let delay = Double(index) * 0.08 + 0.5
            let fadeIn = SKAction.fadeIn(withDuration: 0.4)
            let scaleUp = SKAction.scale(to: 1.0, duration: 0.25)
            scaleUp.timingMode = .easeOut
            let bounce = SKAction.sequence([
                SKAction.scale(to: 1.05, duration: 0.08),
                SKAction.scale(to: 1.0, duration: 0.08)
            ])
            let sequence = SKAction.sequence([
                SKAction.wait(forDuration: delay),
                SKAction.group([fadeIn, scaleUp]),
                bounce
            ])
            button.run(sequence)
        }

        // Arka plan bokeh efektleri
        addBokehBackground(to: menuOverlay!, count: isIPhone ? 10 : 16)
    }

    private func createMenuButton(title: String, name: String, color: SKColor, size: CGSize, position: CGPoint) -> SKShapeNode {
        // iPhone için daha küçük butonlar - cihaz türüne göre
        let isIPhone = isPhoneDevice
        let cornerRadius: CGFloat = isIPhone ? 10 : 16

        let button = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        button.position = position
        button.fillColor = color
        button.strokeColor = SKColor.white.withAlphaComponent(0.25)
        button.lineWidth = isIPhone ? 1.0 : 1.5
        button.name = name
        button.zPosition = 20

        // Çift katmanlı gölge efekti - iPhone için minimal
        let shadowOffset1: CGFloat = isIPhone ? 1.5 : 4
        let shadowOffset2: CGFloat = isIPhone ? 0.75 : 2
        let shadowAlpha1: CGFloat = isIPhone ? 0.12 : 0.25
        let shadowAlpha2: CGFloat = isIPhone ? 0.06 : 0.15

        let shadow1 = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        shadow1.position = CGPoint(x: 0, y: -shadowOffset1)
        shadow1.fillColor = SKColor.black.withAlphaComponent(shadowAlpha1)
        shadow1.strokeColor = .clear
        shadow1.zPosition = -2
        button.addChild(shadow1)

        let shadow2 = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        shadow2.position = CGPoint(x: 0, y: -shadowOffset2)
        shadow2.fillColor = SKColor.black.withAlphaComponent(shadowAlpha2)
        shadow2.strokeColor = .clear
        shadow2.zPosition = -1
        button.addChild(shadow2)

        // Inner glow - iPhone için daha ince
        let innerGlowMargin: CGFloat = isIPhone ? 1.5 : 4
        let innerGlow = SKShapeNode(rectOf: CGSize(width: size.width - innerGlowMargin, height: size.height - innerGlowMargin), cornerRadius: cornerRadius - 2)
        innerGlow.fillColor = .clear
        innerGlow.strokeColor = SKColor.white.withAlphaComponent(0.2)
        innerGlow.lineWidth = isIPhone ? 0.75 : 1
        innerGlow.zPosition = 1
        button.addChild(innerGlow)

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = isIPhone ? 11 : 18
        label.fontColor = .white
        label.text = title
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 2
        label.isUserInteractionEnabled = false
        button.addChild(label)

        // Hafif pulse efekti - iPhone için çok minimal
        let pulseScale: CGFloat = isIPhone ? 1.005 : 1.02
        let pulseDuration: TimeInterval = isIPhone ? 2.5 : 1.5
        let pulse = SKAction.sequence([
            SKAction.scale(to: pulseScale, duration: pulseDuration),
            SKAction.scale(to: 1.0, duration: pulseDuration)
        ])
        button.run(SKAction.repeatForever(pulse))

        return button
    }

    private func createMenuDecorations() {
        let isIPhone = isPhoneDevice

        // iPhone için minimal dekoratif elementler (butonlarla çakışmayacak şekilde)
        if isIPhone {
            // Sadece 2 para kutusu her tarafta - daha kompakt yerleşim
            let values = ["₺10", "₺50", "₺100", "₺250"]
            let spacing: CGFloat = 48
            let startY = size.height / 2 + 70
            let sideOffset: CGFloat = 26

            // Sol taraf
            for i in 0..<2 {
                let moneyBox = createFloatingMoneyBox(
                    value: values[i],
                    position: CGPoint(x: sideOffset, y: startY - CGFloat(i) * spacing),
                    delay: Double(i) * 0.15,
                    isIPhone: true
                )
                menuOverlay!.addChild(moneyBox)
            }

            // Sağ taraf
            for i in 0..<2 {
                let moneyBox = createFloatingMoneyBox(
                    value: values[i + 2],
                    position: CGPoint(x: size.width - sideOffset, y: startY - CGFloat(i) * spacing),
                    delay: Double(i) * 0.15 + 0.2,
                    isIPhone: true
                )
                menuOverlay!.addChild(moneyBox)
            }

            // Sadece 2 sparkle efekti - üst köşelerde, butonlara uzak
            for i in 0..<2 {
                let sparkle = createSparkle(
                    position: CGPoint(
                        x: i == 0 ? 26 : size.width - 26,
                        y: size.height - 24
                    ),
                    delay: Double(i) * 0.3,
                    isIPhone: true
                )
                menuOverlay!.addChild(sparkle)
            }
        } else {
            // Tam dekorasyon için iPad ve daha büyük ekranlar
            let values = ["₺10", "₺50", "₺100", "₺250", "₺500", "₺1M"]
            let spacing: CGFloat = 90
            let startY = size.height / 2 + 120

            // Sol taraf - üstten alta
            for i in 0..<3 {
                let moneyBox = createFloatingMoneyBox(
                    value: values[i],
                    position: CGPoint(x: 50, y: startY - CGFloat(i) * spacing),
                    delay: Double(i) * 0.15,
                    isIPhone: false
                )
                menuOverlay!.addChild(moneyBox)
            }

            // Sağ taraf - simetrik
            for i in 0..<3 {
                let moneyBox = createFloatingMoneyBox(
                    value: values[i + 3],
                    position: CGPoint(x: size.width - 50, y: startY - CGFloat(i) * spacing),
                    delay: Double(i) * 0.15 + 0.2,
                    isIPhone: false
                )
                menuOverlay!.addChild(moneyBox)
            }

            // Üst köşelerde yıldız/parlama efekti
            for i in 0..<4 {
                let sparkle = createSparkle(
                    position: CGPoint(
                        x: i < 2 ? 30 : size.width - 30,
                        y: i % 2 == 0 ? size.height - 30 : size.height - 70
                    ),
                    delay: Double(i) * 0.3,
                    isIPhone: false
                )
                menuOverlay!.addChild(sparkle)
            }
        }
    }

    private func createFloatingMoneyBox(value: String, position: CGPoint, delay: TimeInterval, isIPhone: Bool) -> SKNode {
        let container = SKNode()
        container.position = position
        container.alpha = 0

        // iPhone için çok daha küçük ve ince kutu
        let boxSize = isIPhone ? CGSize(width: 32, height: 24) : CGSize(width: 48, height: 38)
        let cornerRadius: CGFloat = isIPhone ? 5 : 8
        let fontSize: CGFloat = isIPhone ? 8 : 11

        let box = SKShapeNode(rectOf: boxSize, cornerRadius: cornerRadius)
        box.fillColor = SKColor(red: 0.1, green: 0.1, blue: 0.15, alpha: 0.75)
        box.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 0.5)
        box.lineWidth = isIPhone ? 1.0 : 2
        container.addChild(box)

        // Para değeri
        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = fontSize
        label.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        label.text = value
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        container.addChild(label)

        // Smooth yüzen animasyon - iPhone için minimal hareket
        let fadeIn = SKAction.fadeAlpha(to: isIPhone ? 0.7 : 0.85, duration: 0.4)
        let floatDistance: CGFloat = isIPhone ? 6 : 12
        let floatDuration: TimeInterval = isIPhone ? 3.0 : 2.0
        let floatUp = SKAction.moveBy(x: 0, y: floatDistance, duration: floatDuration)
        let floatDown = SKAction.moveBy(x: 0, y: -floatDistance, duration: floatDuration)
        let float = SKAction.sequence([floatUp, floatDown])
        let repeatFloat = SKAction.repeatForever(float)

        let sequence = SKAction.sequence([
            SKAction.wait(forDuration: delay),
            fadeIn,
            repeatFloat
        ])
        container.run(sequence)

        return container
    }

    private func createSparkle(position: CGPoint, delay: TimeInterval, isIPhone: Bool) -> SKNode {
        let radius: CGFloat = isIPhone ? 1.5 : 3
        let sparkle = SKShapeNode(circleOfRadius: radius)
        sparkle.position = position
        sparkle.fillColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 0.0)
        sparkle.strokeColor = .clear
        sparkle.zPosition = 5

        // Parlama animasyonu - iPhone için minimal
        let maxAlpha: CGFloat = isIPhone ? 0.5 : 0.8
        let fadeIn = SKAction.fadeAlpha(to: maxAlpha, duration: 0.3)
        let fadeOut = SKAction.fadeAlpha(to: 0.0, duration: 0.3)
        let maxScale: CGFloat = isIPhone ? 1.2 : 1.5
        let minScale: CGFloat = isIPhone ? 0.3 : 0.5
        let scale = SKAction.sequence([
            SKAction.scale(to: maxScale, duration: 0.3),
            SKAction.scale(to: minScale, duration: 0.3)
        ])
        let waitDuration: TimeInterval = isIPhone ? 1.5 : 1.0
        let sparkleSequence = SKAction.sequence([
            SKAction.wait(forDuration: delay),
            SKAction.group([fadeIn, scale]),
            SKAction.wait(forDuration: waitDuration),
            SKAction.group([fadeOut, SKAction.scale(to: 0.1, duration: 0.3)])
        ])
        sparkle.run(SKAction.repeatForever(sparkleSequence))

        return sparkle
    }

    private func hideMainMenu() {
        menuOverlay?.removeFromParent()
        menuOverlay = nil
        menuButtons.removeAll()
    }

    // MARK: - Game Start
    private func startGame() {
        startButton?.removeFromParent()
        startButton = nil

        instructionLabel.text = "select_your_box".localized
        roundInfoLabel.text = "select_box_message".localized
        gameState.currentPhase = .selectingPlayerBox

        displayBoxes()

        // Kutu animasyonu - daha dramatik
        for (index, box) in gameState.boxes.enumerated() {
            let delay = Double(index) * 0.04
            box.node?.setScale(0)
            box.node?.alpha = 0

            let wait = SKAction.wait(forDuration: delay)
            let fadeIn = SKAction.fadeIn(withDuration: 0.3)
            let scaleUp = SKAction.scale(to: 1.0, duration: 0.4)
            scaleUp.timingMode = .easeOut
            let bounce = SKAction.sequence([
                SKAction.scale(to: 1.1, duration: 0.1),
                SKAction.scale(to: 1.0, duration: 0.1)
            ])

            let appear = SKAction.group([fadeIn, scaleUp])
            let sequence = SKAction.sequence([wait, appear, bounce])
            box.node?.run(sequence)
        }
        
        updateHUD(animated: true)
    }

    private func displayBoxes() {
        // 26 kutuyu ekran görüntüsündeki gibi yerleştir - LANDSCAPE için
        // Sıra düzeni: 5-5-3-5-5-3
        let rows = [
            (count: 5, y: 2),
            (count: 5, y: 1),
            (count: 3, y: 0),
            (count: 5, y: -1),
            (count: 5, y: -2),
            (count: 3, y: -3)
        ]

        var boxIndex = 0
        
        // Use current theme for boxes
        let theme = ThemeManager.shared.currentTheme

        for row in rows {
            let boxCount = row.count
            let rowY = row.y
            let rowWidth = CGFloat(boxCount) * (boxSize.width + boxSpacing) - boxSpacing
            let startX = -rowWidth / 2

            for col in 0..<boxCount {
                guard boxIndex < gameState.boxes.count else { break }
                let box = gameState.boxes[boxIndex]

                // Çanta container - metalik görünüm
                let boxNode = SKSpriteNode(color: .clear, size: boxSize)
                boxNode.position = CGPoint(
                    x: startX + CGFloat(col) * (boxSize.width + boxSpacing) + boxSize.width / 2,
                    y: CGFloat(rowY) * (boxSize.height + boxSpacing)
                )
                boxNode.name = "box_\(box.id)"
                boxNode.zPosition = 1

                // Ana çanta gövdesi - use theme color
                let bgLayer = SKShapeNode(rectOf: boxSize, cornerRadius: 8)
                bgLayer.fillColor = theme.boxColor
                bgLayer.strokeColor = SKColor(red: 0.4, green: 0.4, blue: 0.45, alpha: 1.0)
                bgLayer.lineWidth = 2
                bgLayer.isUserInteractionEnabled = false
                boxNode.addChild(bgLayer)

                // Metalik parlaklık efekti - üst highlight
                let topHighlight = SKShapeNode(rectOf: CGSize(width: boxSize.width * 0.85, height: boxSize.height * 0.3), cornerRadius: 6)
                topHighlight.fillColor = .clear
                topHighlight.strokeColor = .clear
                topHighlight.position = CGPoint(x: 0, y: boxSize.height * 0.25)
                topHighlight.isUserInteractionEnabled = false
                boxNode.addChild(topHighlight)

                // Metalik parlaklık efekti - orta highlight
                let middleHighlight = SKShapeNode(rectOf: CGSize(width: boxSize.width * 0.7, height: boxSize.height * 0.2), cornerRadius: 4)
                middleHighlight.fillColor = .clear
                middleHighlight.strokeColor = .clear
                middleHighlight.position = CGPoint(x: 0, y: boxSize.height * 0.05)
                middleHighlight.isUserInteractionEnabled = false
                boxNode.addChild(middleHighlight)

                // Alt gölge efekti
                let bottomShadow = SKShapeNode(rectOf: CGSize(width: boxSize.width * 0.9, height: boxSize.height * 0.25), cornerRadius: 5)
                bottomShadow.fillColor = .clear
                bottomShadow.strokeColor = .clear
                bottomShadow.position = CGPoint(x: 0, y: -boxSize.height * 0.3)
                bottomShadow.isUserInteractionEnabled = false
                boxNode.addChild(bottomShadow)

                // Çanta sapları - kutunun üstünde, üst üste binmeyen
                let handleWidth = boxSize.width * 0.6
                let handleHeight = boxSize.height * 0.08
                let handleThickness: CGFloat = 4
                let handleYOffset = boxSize.height * 0.35 // Sapların kutu üstündeki mesafesi

                // Sol sap
                let leftHandle = SKShapeNode(rectOf: CGSize(width: handleWidth/2, height: handleHeight), cornerRadius: handleThickness)
                leftHandle.fillColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
                leftHandle.strokeColor = SKColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1.0)
                leftHandle.lineWidth = 2
                leftHandle.position = CGPoint(x: -handleWidth/4, y: handleYOffset)
                leftHandle.zPosition = 0.5 // Kutunun arkasında
                leftHandle.isUserInteractionEnabled = false
                boxNode.addChild(leftHandle)

                // Sağ sap
                let rightHandle = SKShapeNode(rectOf: CGSize(width: handleWidth/2, height: handleHeight), cornerRadius: handleThickness)
                rightHandle.fillColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
                rightHandle.strokeColor = SKColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1.0)
                rightHandle.lineWidth = 2
                rightHandle.position = CGPoint(x: handleWidth/4, y: handleYOffset)
                rightHandle.zPosition = 0.5 // Kutunun arkasında
                rightHandle.isUserInteractionEnabled = false
                boxNode.addChild(rightHandle)

                // Sapları birleştiren üst kemer
                let handleArc = SKShapeNode()
                let path = CGMutablePath()
                let arcRadius = handleWidth / 2
                let arcStart = CGPoint(x: -arcRadius, y: handleYOffset)
                let arcEnd = CGPoint(x: arcRadius, y: handleYOffset)
                let arcControl = CGPoint(x: 0, y: handleYOffset + handleHeight * 1.5)
                
                path.move(to: arcStart)
                path.addQuadCurve(to: arcEnd, control: arcControl)
                handleArc.path = path
                handleArc.strokeColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
                handleArc.fillColor = .clear
                handleArc.lineWidth = 4
                handleArc.zPosition = 0.5 // Kutunun arkasında
                handleArc.isUserInteractionEnabled = false
                boxNode.addChild(handleArc)

                // Metalik yansıma noktaları
                for _ in 0..<3 {
                    let sparkle = SKShapeNode(circleOfRadius: 1.5)
                    sparkle.fillColor = SKColor(red: 0.95, green: 0.95, blue: 0.98, alpha: 0.8)
                    sparkle.strokeColor = .clear
                    let sparkleX = CGFloat.random(in: -boxSize.width * 0.3...boxSize.width * 0.3)
                    let sparkleY = CGFloat.random(in: -boxSize.height * 0.2...boxSize.height * 0.3)
                    sparkle.position = CGPoint(x: sparkleX, y: sparkleY)
                    sparkle.zPosition = 3
                    sparkle.isUserInteractionEnabled = false
                    boxNode.addChild(sparkle)
                }

                // Kutu numarası - metalik kutu üzerinde
                let labelFontSize = boxSize.width * 0.4 // Kutu boyutuna göre
                let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
                label.fontSize = labelFontSize
                label.fontColor = SKColor(red: 0.2, green: 0.2, blue: 0.25, alpha: 1.0) // Koyu renk metalik görünüm için
                label.text = "\(box.id)"
                label.verticalAlignmentMode = .center
                label.horizontalAlignmentMode = .center
                label.zPosition = 4
                label.isUserInteractionEnabled = false
                boxNode.addChild(label)

                box.node = boxNode
                box.labelNode = label
                boxContainer.addChild(boxNode)

                boxIndex += 1
            }
        }
    }

    // MARK: - Touch Handling
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNode = atPoint(location)

        handleTouch(node: touchedNode, location: location)
    }

    private func handleTouch(node: SKNode, location: CGPoint) {
        // Menü butonları
        if node.name == "newGameButton" || node.parent?.name == "newGameButton" {
            hideMainMenu()
            startGame()
            return
        }

        if node.name == "settingsButton" || node.parent?.name == "settingsButton" {
            showSettingsMenu()
            return
        }

        if node.name == "themesButton" || node.parent?.name == "themesButton" {
            showThemeSelection()
            return
        }

        if node.name == "languageButton" || node.parent?.name == "languageButton" {
            showLanguageSelection()
            return
        }

        if node.name == "aboutButton" || node.parent?.name == "aboutButton" {
            showAboutScreen()
            return
        }

        if node.name == "exitButton" || node.parent?.name == "exitButton" {
            exitGame()
            return
        }

        // Ayarlar menüsü butonları
        if node.name == "backFromSettings" || node.parent?.name == "backFromSettings" {
            childNode(withName: "settingsOverlay")?.removeFromParent()
            return
        }

        if node.name == "soundToggle" || node.parent?.name == "soundToggle" {
            toggleSound(node: node)
            return
        }

        if node.name == "musicToggle" || node.parent?.name == "musicToggle" {
            toggleMusic(node: node)
            return
        }

        // Hakkında menüsü butonları
        if node.name == "backFromAbout" || node.parent?.name == "backFromAbout" {
            childNode(withName: "aboutOverlay")?.removeFromParent()
            return
        }

        // Dil seçimi menüsü butonları
        if node.name == "backFromLanguage" || node.parent?.name == "backFromLanguage" {
            childNode(withName: "languageOverlay")?.removeFromParent()
            return
        }

        if node.name == "turkishLanguage" || node.parent?.name == "turkishLanguage" {
            localizationManager.setLanguage(.turkish)
            NotificationCenter.default.post(name: .languageChanged, object: nil)
            childNode(withName: "languageOverlay")?.removeFromParent()
            return
        }

        if node.name == "englishLanguage" || node.parent?.name == "englishLanguage" {
            localizationManager.setLanguage(.english)
            NotificationCenter.default.post(name: .languageChanged, object: nil)
            childNode(withName: "languageOverlay")?.removeFromParent()
            return
        }

        // Tema seçimi menüsü butonları
        if node.name == "backFromThemes" || node.parent?.name == "backFromThemes" {
            childNode(withName: "themesOverlay")?.removeFromParent()
            return
        }

        // Tema seçimi butonları
        if node.name?.starts(with: "theme_") == true || node.parent?.name?.starts(with: "theme_") == true {
            let themeNode = node.name?.starts(with: "theme_") == true ? node : node.parent!
            if let themeName = themeNode.name?.replacingOccurrences(of: "theme_", with: ""),
               let themeType = ThemeType(rawValue: themeName) {
                ThemeManager.shared.setTheme(themeType)
                childNode(withName: "themesOverlay")?.removeFromParent()
                applyThemeToCurrentScene()
            }
            return
        }

        // Çıkış onayı butonları
        if node.name == "confirmExit" || node.parent?.name == "confirmExit" {
            // Uygulamadan çık
            exit(0)
            return
        }

        if node.name == "cancelExit" || node.parent?.name == "cancelExit" {
            childNode(withName: "exitOverlay")?.removeFromParent()
            return
        }

        // Eski başlat butonu (geriye dönük uyumluluk)
        if node.name == "startButton" || node.parent?.name == "startButton" {
            startGame()
            return
        }

        // Kutu seçimi - hem node hem de parent'ını kontrol et
        if let nodeName = node.name, nodeName.starts(with: "box_") {
            handleBoxTouch(node: node)
            return
        }

        // Parent node kontrol et (child node'a tıklanmışsa)
        if let parentName = node.parent?.name, parentName.starts(with: "box_") {
            handleBoxTouch(node: node.parent!)
            return
        }

        // VARIM butonu
        if node.name == "acceptOfferButton" || node.parent?.name == "acceptOfferButton" {
            acceptBankOffer()
            return
        }

        // YOKUM butonu
        if node.name == "rejectOfferButton" || node.parent?.name == "rejectOfferButton" {
            rejectBankOffer()
            return
        }

        // Kutu değiştirme butonu
        if node.name == "swapYesButton" || node.parent?.name == "swapYesButton" {
            performBoxSwap()
            return
        }

        // Değiştirme - hayır
        if node.name == "swapNoButton" || node.parent?.name == "swapNoButton" {
            openPlayerBox()
            return
        }

        // Yeniden başlat
        if node.name == "restartButton" || node.parent?.name == "restartButton" {
            restartGame()
            return
        }
    }

    private func handleBoxTouch(node: SKNode) {
        guard let boxName = node.name,
              let boxIdStr = boxName.split(separator: "_").last,
              let boxId = Int(boxIdStr) else { return }

        let box = gameState.boxes.first { $0.id == boxId }

        guard let selectedBox = box, !selectedBox.isOpened else {
            print("❌ Box touch rejected: box=\(box?.id ?? -1), isOpened=\(box?.isOpened ?? false)")
            return
        }

        print("📦 Box touched: id=\(boxId), phase=\(gameState.currentPhase), round=\(gameState.currentRound), opened=\(gameState.boxesOpenedInCurrentRound)/\(gameState.boxesToOpenThisRound)")

        switch gameState.currentPhase {
        case .selectingPlayerBox:
            selectPlayerBox(selectedBox)
        case .openingBoxes:
            openBox(selectedBox)
        default:
            print("⚠️ Box touch ignored: currentPhase=\(gameState.currentPhase)")
            break
        }
    }

    // MARK: - Player Box Selection
    private func selectPlayerBox(_ box: Box) {
        box.isPlayerBox = true
        gameState.playerBox = box

        // HEMEN phase'i değiştir ki tekrar seçilemesin
        gameState.currentPhase = .initial
        
        // Use current theme for player box
        let theme = ThemeManager.shared.currentTheme

        // Kutuyu vurgula - altın rengi metalik görünüm + parlama efekti
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.3, duration: 0.15),
            SKAction.scale(to: 1.1, duration: 0.15),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        box.node?.run(pulse)

        // Ana çanta gövdesini tema rengi yap
        if let bgLayer = box.node?.children.first as? SKShapeNode {
            bgLayer.fillColor = theme.playerBoxColor
            bgLayer.strokeColor = SKColor(red: 0.7, green: 0.55, blue: 0.1, alpha: 1.0)

            // Parlama efekti
            let glow = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.8, duration: 0.5),
                SKAction.fadeAlpha(to: 1.0, duration: 0.5)
            ])
            bgLayer.run(SKAction.repeatForever(glow))
        }

        // Highlight katmanlarını altın tonunda güncelle
        if box.node?.children.count ?? 0 > 1 {
            for child in box.node!.children {
                if let highlight = child as? SKShapeNode, child.name == nil {
                    // SKColor'dan RGBA değerlerini al
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    highlight.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                    
                    if red > 0.8 && green > 0.8 && blue > 0.8 {
                        // Beyaza yakın highlight'ları altın tonuna çevir
                        highlight.fillColor = SKColor(red: 1.0, green: 0.95, blue: 0.7, alpha: alpha)
                    }
                }
            }
        }

        // Sapları da altın tonunda güncelle
        for child in box.node!.children {
            if let handle = child as? SKShapeNode {
                // SKColor'dan RGBA değerlerini al
                var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                handle.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                
                if red > 0.6 && red < 0.7 {
                    // Gri sapları altın tonuna çevir
                    handle.fillColor = SKColor(red: 0.85, green: 0.75, blue: 0.3, alpha: 1.0)
                    handle.strokeColor = SKColor(red: 0.6, green: 0.45, blue: 0.1, alpha: 1.0)
                }
            }
        }

        // Parçacık efekti
        createSparkleEffect(at: box.node!.position, in: boxContainer)

        playerBoxLabel.text = "\(box.id)"
        roundInfoLabel.text = "your_box".localized(arguments: box.id)

        // İkinci satırı gizle
        if let secondLine = bottomBar.children.first(where: { $0.name == "secondLineLabel" }) {
            secondLine.removeFromParent()
        }

        // İlk turu başlat
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.startRound()
        }
    }

    private func startRound() {
        gameState.currentRound += 1
        gameState.startNewRound()

        instructionLabel.text = "round_info".localized(arguments: gameState.currentRound, gameState.boxesToOpenThisRound)
        roundInfoLabel.text = "round_info_2".localized(arguments: gameState.boxesToOpenThisRound)

        // Tur başlangıç animasyonu - daha belirgin
        let flash = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.2),
            SKAction.scale(to: 1.0, duration: 0.2)
        ])
        instructionLabel.run(SKAction.repeat(flash, count: 2))

        let colorFlash = SKAction.sequence([
            SKAction.colorize(with: .yellow, colorBlendFactor: 1.0, duration: 0.2),
            SKAction.colorize(withColorBlendFactor: 0, duration: 0.2)
        ])
        instructionLabel.run(colorFlash)
        
        updateHUD(animated: true)
    }

    // MARK: - Box Opening
    private func openBox(_ box: Box) {
        guard !box.isPlayerBox && !box.isOpened else {
            print("❌ openBox rejected: isPlayerBox=\(box.isPlayerBox), isOpened=\(box.isOpened)")
            return
        }
        guard gameState.boxesOpenedInCurrentRound < gameState.boxesToOpenThisRound else {
            print("❌ openBox rejected: opened \(gameState.boxesOpenedInCurrentRound)/\(gameState.boxesToOpenThisRound) already")
            return
        }

        print("✅ Opening box \(box.id)")

        box.isOpened = true
        gameState.boxesOpenedInCurrentRound += 1
        updateHUD(animated: true)

        // Phase'i geçici olarak değiştir - başka kutular tıklanmasın
        let previousPhase = gameState.currentPhase
        gameState.currentPhase = .initial

        // TAM EKRAN KUTU AÇILMA ANİMASYONU
        showFullScreenBoxReveal(forBox: box) { [weak self] in
            guard let self = self else { return }

            // Açılan kutu koyu metalik gri olur
            if let bgLayer = box.node?.children.first as? SKShapeNode {
                bgLayer.fillColor = SKColor(red: 0.45, green: 0.45, blue: 0.48, alpha: 1.0)
                bgLayer.strokeColor = SKColor(red: 0.25, green: 0.25, blue: 0.28, alpha: 1.0)
            }

            // Highlight katmanlarını koyu gri yap
            if box.node?.children.count ?? 0 > 1 {
                for child in box.node!.children {
                    if let highlight = child as? SKShapeNode, child.name == nil {
                        // SKColor'dan RGBA değerlerini al
                        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                        highlight.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                        
                        if red > 0.7 && green > 0.7 && blue > 0.7 {
                            // Parlak highlight'ları mat gri yap
                            highlight.fillColor = SKColor(red: 0.5, green: 0.5, blue: 0.53, alpha: alpha * 0.5)
                        }
                    }
                }
            }

            // Sapları da koyu gri yap
            for child in box.node!.children {
                if let handle = child as? SKShapeNode {
                    // SKColor'dan RGBA değerlerini al
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    handle.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                    
                    if red > 0.6 && red < 0.9 {
                        // Altın veya gri sapları koyu gri yap
                        handle.fillColor = SKColor(red: 0.4, green: 0.4, blue: 0.43, alpha: 1.0)
                        handle.strokeColor = SKColor(red: 0.2, green: 0.2, blue: 0.23, alpha: 1.0)
                    }
                }
            }

            // Para değerini göster - daha küçük font boyutu kullan
            box.labelNode?.text = box.moneyValue.displayText
            box.labelNode?.fontSize = (box.labelNode?.fontSize ?? 20) * 0.7 // Font boyutunu %30 küçült
            box.labelNode?.horizontalAlignmentMode = .center // Metni ortala
            box.labelNode?.verticalAlignmentMode = .center // Dikey olarak ortala

            // Para panelinden değeri çiz
            self.strikeMoneyValue(box.moneyValue.amount)

            // Kalan kutu sayısını güncelle
            let remaining = self.gameState.boxesToOpenThisRound - self.gameState.boxesOpenedInCurrentRound
            if remaining > 0 {
                self.roundInfoLabel.text = "remaining_boxes".localized(arguments: remaining)
            }

            // Phase'i geri al - kutular tekrar tıklanabilir
            self.gameState.currentPhase = previousPhase

            // Tur tamamlandıysa
            if self.gameState.boxesOpenedInCurrentRound >= self.gameState.boxesToOpenThisRound {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.checkRoundCompletion()
                }
            }
        }
    }

    private func animateBoxOpening(_ box: Box) {
        guard let node = box.node else { return }

        // Daha gösterişli açılma animasyonu - metinlerin düzgün kalması için tam tur (2π)
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.6)
        let scaleUp = SKAction.scale(to: 1.5, duration: 0.3)
        let scaleDown = SKAction.scale(to: 1.0, duration: 0.3)
        let shake = SKAction.sequence([
            SKAction.moveBy(x: -5, y: 0, duration: 0.05),
            SKAction.moveBy(x: 10, y: 0, duration: 0.05),
            SKAction.moveBy(x: -10, y: 0, duration: 0.05),
            SKAction.moveBy(x: 5, y: 0, duration: 0.05)
        ])

        let scaleSequence = SKAction.sequence([scaleUp, scaleDown])
        let group = SKAction.group([rotate, scaleSequence, shake])
        node.run(group)
    }

    private func strikeMoneyValue(_ amount: Int) {
        guard let label = moneyLabels.first(where: { $0.name == "money_\(amount)" }) else { return }
        guard let container = label.parent as? SKShapeNode else { return }

        // Kutuyu karart - animasyonlu
        let darken = SKAction.colorize(with: SKColor(red: 0.3, green: 0.3, blue: 0.3, alpha: 1.0), colorBlendFactor: 1.0, duration: 0.3)
        container.run(darken)

        label.fontColor = SKColor(red: 0.6, green: 0.6, blue: 0.6, alpha: 1.0)

        // Üzeri çizili efekt
        let line = SKShapeNode()
        let path = CGMutablePath()
        path.move(to: CGPoint(x: -70, y: 0))
        path.addLine(to: CGPoint(x: 70, y: 0))
        line.path = path
        line.strokeColor = .red
        line.lineWidth = 3
        label.addChild(line)

        // Çizgi animasyonu - sol'dan sağa çiz
        line.alpha = 0
        line.xScale = 0
        let reveal = SKAction.group([
            SKAction.fadeIn(withDuration: 0.4),
            SKAction.scaleX(to: 1.0, duration: 0.4)
        ])
        line.run(reveal)
    }

    // MARK: - Particle Effects
    private func createSparkleEffect(at position: CGPoint, in parent: SKNode) {
        for _ in 0..<15 {
            let sparkle = SKShapeNode(circleOfRadius: 3)
            sparkle.fillColor = .yellow
            sparkle.strokeColor = .orange
            sparkle.position = position
            sparkle.zPosition = 100
            parent.addChild(sparkle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 30...60)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.6)
            let fade = SKAction.fadeOut(withDuration: 0.6)
            let scale = SKAction.scale(to: 0, duration: 0.6)
            let group = SKAction.group([move, fade, scale])
            let remove = SKAction.removeFromParent()

            sparkle.run(SKAction.sequence([group, remove]))
        }
    }

    private func createBoxOpenEffect(at position: CGPoint, value: Int, in parent: SKNode) {
        // Değere göre renk belirle
        let color: UIColor
        if value >= 100_000 {
            color = .red // Büyük değerler
        } else if value >= 1_000 {
            color = .yellow // Orta değerler
        } else {
            color = .cyan // Küçük değerler
        }

        // Parçacıklar
        for _ in 0..<20 {
            let particle = SKShapeNode(circleOfRadius: 4)
            particle.fillColor = color
            particle.strokeColor = .white
            particle.lineWidth = 1
            particle.position = position
            particle.zPosition = 50
            parent.addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 40...80)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 0.8)
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 0.8)
            let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.8)
            let group = SKAction.group([move, fade, rotate])
            let remove = SKAction.removeFromParent()

            particle.run(SKAction.sequence([group, remove]))
        }
    }

    // MARK: - Round Completion
    private func checkRoundCompletion() {
        let remainingBoxes = gameState.getRemainingBoxCount()

        // Son 2 kutu kaldıysa değiştirme teklifi
        if remainingBoxes == 2 {
            showBoxSwapOffer()
            return
        }

        // Oyun bittiyse
        if remainingBoxes == 1 {
            openPlayerBox()
            return
        }

        // Banka teklifi göster
        showBankOffer()
    }

    // MARK: - Bank Offer
    private func showBankOffer() {
        gameState.currentPhase = .bankOffer

        let offer = gameState.calculateBankOffer()
        gameState.lastBankOffer = offer
        updateHUD(animated: true)

        // Overlay oluştur
        offerOverlay = SKNode()
        offerOverlay!.zPosition = 100
        addChild(offerOverlay!)

        // Karartma
        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.85), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.zPosition = 0
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        offerOverlay!.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        // Teklif kutusu
        let offerBox = SKShapeNode(rectOf: CGSize(width: 380, height: 450), cornerRadius: 20)
        offerBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        offerBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        offerBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        offerBox.lineWidth = 4
        offerBox.zPosition = 1
        offerOverlay!.addChild(offerBox)

        // Başlık
        let bankLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        bankLabel.fontSize = 32
        bankLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        bankLabel.text = "bank_offer".localized
        bankLabel.position = CGPoint(x: 0, y: 160)
        offerBox.addChild(bankLabel)

        // Telefon animasyonu
        let phoneIcon = SKLabelNode(text: "📞")
        phoneIcon.fontSize = 70
        phoneIcon.position = CGPoint(x: 0, y: 80)
        offerBox.addChild(phoneIcon)

        let shake = SKAction.sequence([
            SKAction.rotate(byAngle: 0.3, duration: 0.1),
            SKAction.rotate(byAngle: -0.6, duration: 0.1),
            SKAction.rotate(byAngle: 0.3, duration: 0.1)
        ])
        phoneIcon.run(SKAction.repeat(shake, count: 5))

        // Teklif tutarı - counter efekti
        let offerLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        offerLabel.fontSize = 48
        offerLabel.fontColor = .white
        offerLabel.text = "₺0"
        offerLabel.position = CGPoint(x: 0, y: 0)
        offerBox.addChild(offerLabel)

        // Sayı artış animasyonu
        animateCountUp(label: offerLabel, to: offer, duration: 1.5)

        // Soru
        let questionLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        questionLabel.fontSize = 20
        questionLabel.fontColor = .white
        questionLabel.text = "accept_offer".localized
        questionLabel.position = CGPoint(x: 0, y: -50)
        offerBox.addChild(questionLabel)

        // VARIM butonu
        let acceptButton = createButton(
            text: "varim_button".localized,
            color: SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0),
            position: CGPoint(x: -90, y: -140),
            name: "acceptOfferButton",
            width: 140
        )
        offerBox.addChild(acceptButton)

        // YOKUM butonu
        let rejectButton = createButton(
            text: "yokum_button".localized,
            color: SKColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1.0),
            position: CGPoint(x: 90, y: -140),
            name: "rejectOfferButton",
            width: 140
        )
        offerBox.addChild(rejectButton)

        // Animasyon
        offerBox.setScale(0)
        offerBox.alpha = 0
        let appear = SKAction.group([
            SKAction.scale(to: 1.0, duration: 0.5),
            SKAction.fadeIn(withDuration: 0.5)
        ])
        appear.timingMode = .easeOut
        offerBox.run(appear)
    }

    private func animateCountUp(label: SKLabelNode, to finalValue: Int, duration: TimeInterval) {
        let steps = 30
        let increment = finalValue / steps
        var current = 0

        for i in 0...steps {
            let delay = duration * Double(i) / Double(steps)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                current = min(current + increment, finalValue)
                if i == steps {
                    current = finalValue
                }
                label.text = MoneyValue.formatMoney(current)

                // Her adımda küçük bir bounce
                let bounce = SKAction.sequence([
                    SKAction.scale(to: 1.1, duration: 0.05),
                    SKAction.scale(to: 1.0, duration: 0.05)
                ])
                label.run(bounce)
            }
        }
    }

    private func acceptBankOffer() {
        gameState.totalWinnings = gameState.lastBankOffer

        // Overlay'i HEMEN kaldır
        offerOverlay?.removeFromParent()
        offerOverlay = nil

        // Game over ekranını göster
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.showGameOverScreen(accepted: true)
        }
    }

    private func rejectBankOffer() {
        print("🚫 Bank offer rejected. Starting next round...")

        // Overlay'i kaldır
        offerOverlay?.removeFromParent()
        offerOverlay = nil

        // Bir sonraki tura hemen geç
        startRound()

        print("🔄 After startRound: phase=\(gameState.currentPhase), round=\(gameState.currentRound), toOpen=\(gameState.boxesToOpenThisRound), opened=\(gameState.boxesOpenedInCurrentRound)")
    }

    // MARK: - Box Swap
    private func showBoxSwapOffer() {
        gameState.currentPhase = .finalSwap

        // Overlay oluştur
        offerOverlay = SKNode()
        offerOverlay!.zPosition = 100
        addChild(offerOverlay!)

        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.85), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        offerOverlay!.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        let swapBox = SKShapeNode(rectOf: CGSize(width: 360, height: 360), cornerRadius: 20)
        swapBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        swapBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        swapBox.strokeColor = SKColor(red: 1.0, green: 0.6, blue: 0.2, alpha: 1.0)
        swapBox.lineWidth = 4
        offerOverlay!.addChild(swapBox)

        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = 28
        titleLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.text = "final_decision".localized
        titleLabel.position = CGPoint(x: 0, y: 120)
        swapBox.addChild(titleLabel)

        let messageLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        messageLabel.fontSize = 18
        messageLabel.fontColor = .white
        messageLabel.text = "swap_question".localized
        messageLabel.numberOfLines = 2
        messageLabel.position = CGPoint(x: 0, y: 50)
        swapBox.addChild(messageLabel)

        // EVET butonu
        let yesButton = createButton(
            text: "swap_button".localized,
            color: SKColor(red: 0.2, green: 0.6, blue: 0.9, alpha: 1.0),
            position: CGPoint(x: 0, y: -20),
            name: "swapYesButton",
            width: 200
        )
        swapBox.addChild(yesButton)

        // HAYIR butonu
        let noButton = createButton(
            text: "dont_swap_button".localized,
            color: SKColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1.0),
            position: CGPoint(x: 0, y: -100),
            name: "swapNoButton",
            width: 200
        )
        swapBox.addChild(noButton)

        swapBox.setScale(0)
        swapBox.run(SKAction.scale(to: 1.0, duration: 0.4))
    }

    private func performBoxSwap() {
        // Overlay'i HEMEN kaldır
        offerOverlay?.removeFromParent()
        offerOverlay = nil

        // Phase'i değiştir - artık hiçbir kutu tıklanamaz
        gameState.currentPhase = .gameOver

        // Oyuncunun kutusunu bul ve diğer kalan kutuyu bul
        guard let playerBox = gameState.playerBox else { return }
        guard let otherBox = gameState.boxes.first(where: { !$0.isOpened && !$0.isPlayerBox }) else { return }

        // Kutu değiştirme animasyonu göster
        instructionLabel.text = "boxes_swapping".localized
        roundInfoLabel.text = "boxes_swapped".localized

        // İki kutunun pozisyonlarını animasyonla değiştir
        guard let playerNode = playerBox.node, let otherNode = otherBox.node else { return }

        let playerPos = playerNode.position
        let otherPos = otherNode.position

        let duration: TimeInterval = 1.0

        // Hareket animasyonu
        let playerMove = SKAction.move(to: otherPos, duration: duration)
        playerMove.timingMode = .easeInEaseOut
        let otherMove = SKAction.move(to: playerPos, duration: duration)
        otherMove.timingMode = .easeInEaseOut

        // Dönme efekti ekle
        let rotate = SKAction.rotate(byAngle: .pi * 2, duration: duration)

        // Atlama efekti
        let jumpUp = SKAction.moveBy(x: 0, y: 50, duration: duration / 2)
        jumpUp.timingMode = .easeOut
        let jumpDown = SKAction.moveBy(x: 0, y: -50, duration: duration / 2)
        jumpDown.timingMode = .easeIn

        playerNode.run(SKAction.group([playerMove, rotate]))
        otherNode.run(SKAction.group([otherMove, rotate]))

        DispatchQueue.main.asyncAfter(deadline: .now() + duration + 0.2) { [weak self] in
            guard let self = self else { return }

            // FİZİKSEL olarak kutuları değiştir (playerBox artık diğer kutu olur)
            // Ama MoneyValue'lar yerinde kalır çünkü fiziksel kutuyu değiştiriyoruz

            // playerBox'ı değiştir
            playerBox.isPlayerBox = false
            otherBox.isPlayerBox = true
            self.gameState.playerBox = otherBox

            // Görsel güncelleme
            self.playerBoxLabel.text = "\(otherBox.id)"

            // Eski oyuncu kutusunu normal metalik çanta yap
            if let bgLayer = playerNode.children.first as? SKShapeNode {
                bgLayer.fillColor = SKColor(red: 0.75, green: 0.75, blue: 0.78, alpha: 1.0)
                bgLayer.strokeColor = SKColor(red: 0.4, green: 0.4, blue: 0.45, alpha: 1.0)

                // Parlamayı durdur
                bgLayer.removeAllActions()
            }

            // Eski oyuncu kutusunun highlight'larını normal metalik yap
            for child in playerNode.children {
                if let highlight = child as? SKShapeNode, child.name == nil {
                    // SKColor'dan RGBA değerlerini al
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    highlight.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                    
                    if red > 0.9 && green > 0.8 && blue < 0.8 {
                        // Altın highlight'ları normal metalik tonuna çevir
                        highlight.fillColor = .clear
                    }
                }
            }

            // Eski oyuncu kutusunun saplarını normal yap
            for child in playerNode.children {
                if let handle = child as? SKShapeNode {
                    // SKColor'dan RGBA değerlerini al
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    handle.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                    
                    if red > 0.8 && green > 0.7 && blue < 0.4 {
                        // Altın sapları normal gri tonuna çevir
                        handle.fillColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
                        handle.strokeColor = SKColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1.0)
                    }
                }
            }

            // Yeni oyuncu kutusunu altın metalik yap
            if let bgLayer = otherNode.children.first as? SKShapeNode {
                bgLayer.fillColor = SKColor(red: 0.95, green: 0.85, blue: 0.4, alpha: 1.0)
                bgLayer.strokeColor = SKColor(red: 0.7, green: 0.55, blue: 0.1, alpha: 1.0)

                // Parlama efekti
                let glow = SKAction.sequence([
                    SKAction.fadeAlpha(to: 0.8, duration: 0.5),
                    SKAction.fadeAlpha(to: 1.0, duration: 0.5)
                ])
                bgLayer.run(SKAction.repeatForever(glow))
            }

            // Yeni oyuncu kutusunun highlight'larını altın tonunda güncelle
            for child in otherNode.children {
                if let highlight = child as? SKShapeNode, child.name == nil {
                    // SKColor'dan RGBA değerlerini al
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    highlight.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                    
                    if red > 0.8 && green > 0.8 && blue > 0.8 {
                        // Beyaza yakın highlight'ları altın tonuna çevir
                        highlight.fillColor = SKColor(red: 1.0, green: 0.95, blue: 0.7, alpha: alpha)
                    }
                }
            }

            // Yeni oyuncu kutusunun saplarını altın tonunda güncelle
            for child in otherNode.children {
                if let handle = child as? SKShapeNode {
                    // SKColor'dan RGBA değerlerini al
                    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
                    handle.fillColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
                    
                    if red > 0.6 && red < 0.7 {
                        // Gri sapları altın tonuna çevir
                        handle.fillColor = SKColor(red: 0.85, green: 0.75, blue: 0.3, alpha: 1.0)
                        handle.strokeColor = SKColor(red: 0.6, green: 0.45, blue: 0.1, alpha: 1.0)
                    }
                }
            }

            self.instructionLabel.text = "new_box".localized
            self.roundInfoLabel.text = "new_box_info".localized(arguments: otherBox.id)

            // Yeni kutuyu aç
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.openPlayerBox()
            }
        }
    }

    // MARK: - Full Screen Box Reveal (for all boxes)
    private func showFullScreenBoxReveal(forBox box: Box, completion: @escaping () -> Void) {
        // Tam ekran overlay oluştur
        let revealOverlay = SKNode()
        revealOverlay.zPosition = 300
        revealOverlay.name = "revealOverlay"
        addChild(revealOverlay)

        // Siyah arka plan
        let blackBg = SKSpriteNode(color: .black, size: size)
        blackBg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        blackBg.alpha = 0
        blackBg.isUserInteractionEnabled = false
        revealOverlay.addChild(blackBg)

        // Fade in
        blackBg.run(SKAction.fadeIn(withDuration: 0.3))

        // Büyük çanta oluştur
        let bigBoxSize = CGSize(width: 200, height: 180)
        let bigBox = SKSpriteNode(color: .clear, size: bigBoxSize)
        bigBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bigBox.zPosition = 10
        bigBox.alpha = 0
        revealOverlay.addChild(bigBox)

        // Çanta arka planı - metalik gümüş
        let bgLayer = SKShapeNode(rectOf: bigBoxSize, cornerRadius: 12)
        bgLayer.fillColor = SKColor(red: 0.75, green: 0.75, blue: 0.78, alpha: 1.0)
        bgLayer.strokeColor = SKColor(red: 0.4, green: 0.4, blue: 0.45, alpha: 1.0)
        bgLayer.lineWidth = 5
        bgLayer.isUserInteractionEnabled = false
        bigBox.addChild(bgLayer)

        // Metalik parlaklık - üst highlight
        let topHighlight = SKShapeNode(rectOf: CGSize(width: bigBoxSize.width * 0.85, height: bigBoxSize.height * 0.3), cornerRadius: 8)
        topHighlight.fillColor = .clear
        topHighlight.strokeColor = .clear
        topHighlight.position = CGPoint(x: 0, y: bigBoxSize.height * 0.25)
        topHighlight.isUserInteractionEnabled = false
        bigBox.addChild(topHighlight)

        // Metalik parlaklık - orta highlight
        let middleHighlight = SKShapeNode(rectOf: CGSize(width: bigBoxSize.width * 0.7, height: bigBoxSize.height * 0.2), cornerRadius: 6)
        middleHighlight.fillColor = .clear
        middleHighlight.strokeColor = .clear
        middleHighlight.position = CGPoint(x: 0, y: bigBoxSize.height * 0.05)
        middleHighlight.isUserInteractionEnabled = false
        bigBox.addChild(middleHighlight)

        // Alt gölge efekti
        let bottomShadow = SKShapeNode(rectOf: CGSize(width: bigBoxSize.width * 0.9, height: bigBoxSize.height * 0.25), cornerRadius: 8)
        bottomShadow.fillColor = .clear
        bottomShadow.strokeColor = .clear
        bottomShadow.position = CGPoint(x: 0, y: -bigBoxSize.height * 0.3)
        bottomShadow.isUserInteractionEnabled = false
        bigBox.addChild(bottomShadow)

        // Büyük çanta sapları
        let handleWidth = bigBoxSize.width * 0.6
        let handleHeight = bigBoxSize.height * 0.08
        let handleThickness: CGFloat = 6
        let handleYOffset = bigBoxSize.height * 0.35

        // Sol sap
        let leftHandle = SKShapeNode(rectOf: CGSize(width: handleWidth/2, height: handleHeight), cornerRadius: handleThickness)
        leftHandle.fillColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
        leftHandle.strokeColor = SKColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1.0)
        leftHandle.lineWidth = 3
        leftHandle.position = CGPoint(x: -handleWidth/4, y: handleYOffset)
        leftHandle.zPosition = 0.5
        leftHandle.isUserInteractionEnabled = false
        bigBox.addChild(leftHandle)

        // Sağ sap
        let rightHandle = SKShapeNode(rectOf: CGSize(width: handleWidth/2, height: handleHeight), cornerRadius: handleThickness)
        rightHandle.fillColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
        rightHandle.strokeColor = SKColor(red: 0.35, green: 0.35, blue: 0.38, alpha: 1.0)
        rightHandle.lineWidth = 3
        rightHandle.position = CGPoint(x: handleWidth/4, y: handleYOffset)
        rightHandle.zPosition = 0.5
        rightHandle.isUserInteractionEnabled = false
        bigBox.addChild(rightHandle)

        // Sapları birleştiren üst kemer
        let handleArc = SKShapeNode()
        let path = CGMutablePath()
        let arcRadius = handleWidth / 2
        let arcStart = CGPoint(x: -arcRadius, y: handleYOffset)
        let arcEnd = CGPoint(x: arcRadius, y: handleYOffset)
        let arcControl = CGPoint(x: 0, y: handleYOffset + handleHeight * 1.5)
        
        path.move(to: arcStart)
        path.addQuadCurve(to: arcEnd, control: arcControl)
        handleArc.path = path
        handleArc.strokeColor = SKColor(red: 0.65, green: 0.65, blue: 0.68, alpha: 1.0)
        handleArc.fillColor = .clear
        handleArc.lineWidth = 6
        handleArc.zPosition = 0.5
        handleArc.isUserInteractionEnabled = false
        bigBox.addChild(handleArc)

        // Metalik yansıma noktaları
        for _ in 0..<5 {
            let sparkle = SKShapeNode(circleOfRadius: 2)
            sparkle.fillColor = SKColor(red: 0.95, green: 0.95, blue: 0.98, alpha: 0.8)
            sparkle.strokeColor = .clear
            let sparkleX = CGFloat.random(in: -bigBoxSize.width * 0.3...bigBoxSize.width * 0.3)
            let sparkleY = CGFloat.random(in: -bigBoxSize.height * 0.2...bigBoxSize.height * 0.3)
            sparkle.position = CGPoint(x: sparkleX, y: sparkleY)
            sparkle.zPosition = 15
            sparkle.isUserInteractionEnabled = false
            bigBox.addChild(sparkle)
        }

        // Kutu numarası (başlangıçta)
        let boxNumberLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        boxNumberLabel.fontSize = 80
        boxNumberLabel.fontColor = .white
        boxNumberLabel.text = "\(box.id)"
        boxNumberLabel.verticalAlignmentMode = .center
        boxNumberLabel.zPosition = 5
        boxNumberLabel.name = "boxNumber"
        bigBox.addChild(boxNumberLabel)

        // Para değeri (gizli başlangıçta)
        let moneyLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        moneyLabel.fontSize = 60
        moneyLabel.fontColor = .white
        moneyLabel.text = box.moneyValue.displayText
        moneyLabel.verticalAlignmentMode = .center
        moneyLabel.zPosition = 5
        moneyLabel.alpha = 0
        moneyLabel.name = "moneyValue"
        bigBox.addChild(moneyLabel)

        // Başlık metni
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = 32
        titleLabel.fontColor = .white
        titleLabel.text = "box_opening".localized(arguments: box.id)
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 150)
        titleLabel.zPosition = 10
        titleLabel.alpha = 0
        revealOverlay.addChild(titleLabel)

        // Animasyon sırası
        let fadeInBox = SKAction.fadeIn(withDuration: 0.4)
        let fadeInTitle = SKAction.fadeIn(withDuration: 0.4)

        bigBox.run(fadeInBox)
        titleLabel.run(fadeInTitle)

        // Kutu dönme animasyonu
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 0.8)
            rotate.timingMode = .easeInEaseOut

            let shake = SKAction.sequence([
                SKAction.moveBy(x: -6, y: 0, duration: 0.06),
                SKAction.moveBy(x: 12, y: 0, duration: 0.06),
                SKAction.moveBy(x: -12, y: 0, duration: 0.06),
                SKAction.moveBy(x: 6, y: 0, duration: 0.06)
            ])
            let shakeRepeat = SKAction.repeat(shake, count: 2)

            bigBox.run(SKAction.group([rotate, shakeRepeat]))
        }

        // Numarayı kaybet, para değerini göster
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            titleLabel.text = "inside".localized

            let fadeOutNumber = SKAction.sequence([
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.removeFromParent()
            ])
            boxNumberLabel.run(fadeOutNumber)

            let wait = SKAction.wait(forDuration: 0.2)
            let fadeInMoney = SKAction.fadeIn(withDuration: 0.6)
            let scaleUp = SKAction.sequence([
                SKAction.scale(to: 0.5, duration: 0),
                SKAction.scale(to: 1.2, duration: 0.3),
                SKAction.scale(to: 1.0, duration: 0.15)
            ])

            moneyLabel.run(SKAction.sequence([wait, SKAction.group([fadeInMoney, scaleUp])]))

            // Işık efekti
            self.createFullScreenExplosion(at: bigBox.position, value: box.moneyValue.amount, in: revealOverlay)
        }

        // Overlay'i kapat ve completion çağır
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) {
            let fadeOut = SKAction.sequence([
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.removeFromParent()
            ])
            revealOverlay.run(fadeOut) {
                completion()
            }
        }
    }

    // MARK: - Game Over
    private func openPlayerBox() {
        guard let playerBox = gameState.playerBox else { return }

        gameState.currentPhase = .gameOver
        gameState.totalWinnings = playerBox.moneyValue.amount

        // Tam ekran açılış animasyonu göster
        showFullScreenBoxRevealForPlayerBox(playerBox: playerBox)
    }

    private func showFullScreenBoxRevealForPlayerBox(playerBox: Box) {
        // Tam ekran overlay oluştur
        let revealOverlay = SKNode()
        revealOverlay.zPosition = 300
        revealOverlay.name = "revealOverlay"
        addChild(revealOverlay)

        // Siyah arka plan
        let blackBg = SKSpriteNode(color: .black, size: size)
        blackBg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        blackBg.alpha = 0
        blackBg.isUserInteractionEnabled = false
        revealOverlay.addChild(blackBg)

        // Fade in
        blackBg.run(SKAction.fadeIn(withDuration: 0.5))

        // Büyük oyuncu çantası oluştur (ortalanmış)
        let bigBoxSize = CGSize(width: 200, height: 180)
        let bigBox = SKSpriteNode(color: .clear, size: bigBoxSize)
        bigBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        bigBox.zPosition = 10
        bigBox.alpha = 0
        revealOverlay.addChild(bigBox)

        // Oyuncu çantası arka planı - altın metalik
        let bgLayer = SKShapeNode(rectOf: bigBoxSize, cornerRadius: 12)
        bgLayer.fillColor = SKColor(red: 0.95, green: 0.85, blue: 0.4, alpha: 1.0)
        bgLayer.strokeColor = SKColor(red: 0.7, green: 0.55, blue: 0.1, alpha: 1.0)
        bgLayer.lineWidth = 5
        bgLayer.isUserInteractionEnabled = false
        bigBox.addChild(bgLayer)

        // Altın metalik parlaklık - üst highlight
        let topHighlight = SKShapeNode(rectOf: CGSize(width: bigBoxSize.width * 0.85, height: bigBoxSize.height * 0.3), cornerRadius: 8)
        topHighlight.fillColor = SKColor(red: 1.0, green: 0.95, blue: 0.7, alpha: 0.7)
        topHighlight.strokeColor = .clear
        topHighlight.position = CGPoint(x: 0, y: bigBoxSize.height * 0.25)
        topHighlight.isUserInteractionEnabled = false
        bigBox.addChild(topHighlight)

        // Altın metalik parlaklık - orta highlight
        let middleHighlight = SKShapeNode(rectOf: CGSize(width: bigBoxSize.width * 0.7, height: bigBoxSize.height * 0.2), cornerRadius: 6)
        middleHighlight.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.8, alpha: 0.5)
        middleHighlight.strokeColor = .clear
        middleHighlight.position = CGPoint(x: 0, y: bigBoxSize.height * 0.05)
        middleHighlight.isUserInteractionEnabled = false
        bigBox.addChild(middleHighlight)

        // Alt gölge efekti
        let bottomShadow = SKShapeNode(rectOf: CGSize(width: bigBoxSize.width * 0.9, height: bigBoxSize.height * 0.25), cornerRadius: 8)
        bottomShadow.fillColor = SKColor(red: 0.75, green: 0.65, blue: 0.2, alpha: 0.6)
        bottomShadow.strokeColor = .clear
        bottomShadow.position = CGPoint(x: 0, y: -bigBoxSize.height * 0.3)
        bottomShadow.isUserInteractionEnabled = false
        bigBox.addChild(bottomShadow)

        // Büyük oyuncu çantası sapları - altın tonunda
        let handleWidth = bigBoxSize.width * 0.6
        let handleHeight = bigBoxSize.height * 0.08
        let handleThickness: CGFloat = 6
        let handleYOffset = bigBoxSize.height * 0.35

        // Sol sap
        let leftHandle = SKShapeNode(rectOf: CGSize(width: handleWidth/2, height: handleHeight), cornerRadius: handleThickness)
        leftHandle.fillColor = SKColor(red: 0.85, green: 0.75, blue: 0.3, alpha: 1.0)
        leftHandle.strokeColor = SKColor(red: 0.6, green: 0.45, blue: 0.1, alpha: 1.0)
        leftHandle.lineWidth = 3
        leftHandle.position = CGPoint(x: -handleWidth/4, y: handleYOffset)
        leftHandle.zPosition = 0.5
        leftHandle.isUserInteractionEnabled = false
        bigBox.addChild(leftHandle)

        // Sağ sap
        let rightHandle = SKShapeNode(rectOf: CGSize(width: handleWidth/2, height: handleHeight), cornerRadius: handleThickness)
        rightHandle.fillColor = SKColor(red: 0.85, green: 0.75, blue: 0.3, alpha: 1.0)
        rightHandle.strokeColor = SKColor(red: 0.6, green: 0.45, blue: 0.1, alpha: 1.0)
        rightHandle.lineWidth = 3
        rightHandle.position = CGPoint(x: handleWidth/4, y: handleYOffset)
        rightHandle.zPosition = 0.5
        rightHandle.isUserInteractionEnabled = false
        bigBox.addChild(rightHandle)

        // Sapları birleştiren üst kemer
        let handleArc = SKShapeNode()
        let path = CGMutablePath()
        let arcRadius = handleWidth / 2
        let arcStart = CGPoint(x: -arcRadius, y: handleYOffset)
        let arcEnd = CGPoint(x: arcRadius, y: handleYOffset)
        let arcControl = CGPoint(x: 0, y: handleYOffset + handleHeight * 1.5)
        
        path.move(to: arcStart)
        path.addQuadCurve(to: arcEnd, control: arcControl)
        handleArc.path = path
        handleArc.strokeColor = SKColor(red: 0.85, green: 0.75, blue: 0.3, alpha: 1.0)
        handleArc.fillColor = .clear
        handleArc.lineWidth = 6
        handleArc.zPosition = 0.5
        handleArc.isUserInteractionEnabled = false
        bigBox.addChild(handleArc)

        // Altın metalik yansıma noktaları
        for _ in 0..<5 {
            let sparkle = SKShapeNode(circleOfRadius: 2)
            sparkle.fillColor = SKColor(red: 1.0, green: 0.98, blue: 0.9, alpha: 0.8)
            sparkle.strokeColor = .clear
            let sparkleX = CGFloat.random(in: -bigBoxSize.width * 0.3...bigBoxSize.width * 0.3)
            let sparkleY = CGFloat.random(in: -bigBoxSize.height * 0.2...bigBoxSize.height * 0.3)
            sparkle.position = CGPoint(x: sparkleX, y: sparkleY)
            sparkle.zPosition = 15
            sparkle.isUserInteractionEnabled = false
            bigBox.addChild(sparkle)
        }

        // Kutu numarası (başlangıçta)
        let boxNumberLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        boxNumberLabel.fontSize = 80
        boxNumberLabel.fontColor = .black
        boxNumberLabel.text = "\(playerBox.id)"
        boxNumberLabel.verticalAlignmentMode = .center
        boxNumberLabel.zPosition = 5
        boxNumberLabel.name = "boxNumber"
        bigBox.addChild(boxNumberLabel)

        // Para değeri (gizli başlangıçta)
        let moneyLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        moneyLabel.fontSize = 60
        moneyLabel.fontColor = .black
        moneyLabel.text = playerBox.moneyValue.displayText
        moneyLabel.verticalAlignmentMode = .center
        moneyLabel.zPosition = 5
        moneyLabel.alpha = 0
        moneyLabel.name = "moneyValue"
        bigBox.addChild(moneyLabel)

        // Başlık metni
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = 36
        titleLabel.fontColor = .white
        titleLabel.text = "your_box_opening".localized
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 150)
        titleLabel.zPosition = 10
        titleLabel.alpha = 0
        revealOverlay.addChild(titleLabel)

        // Animasyon sırası:
        // 1. Kutu fade in
        let fadeInBox = SKAction.fadeIn(withDuration: 0.6)
        let fadeInTitle = SKAction.fadeIn(withDuration: 0.6)

        bigBox.run(fadeInBox)
        titleLabel.run(fadeInTitle)

        // 2. Kutu dönme ve büyüme animasyonu
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            // Dönme ve sallanma
            let rotate = SKAction.rotate(byAngle: .pi * 2, duration: 1.2)
            rotate.timingMode = .easeInEaseOut

            let shake = SKAction.sequence([
                SKAction.moveBy(x: -8, y: 0, duration: 0.08),
                SKAction.moveBy(x: 16, y: 0, duration: 0.08),
                SKAction.moveBy(x: -16, y: 0, duration: 0.08),
                SKAction.moveBy(x: 8, y: 0, duration: 0.08)
            ])

            let shakeRepeat = SKAction.repeat(shake, count: 3)

            bigBox.run(SKAction.group([rotate, shakeRepeat]))
        }

        // 3. Numarayı kaybet, para değerini göster
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
            titleLabel.text = "inside".localized

            // Numarayı yavaşça kaybet
            let fadeOutNumber = SKAction.sequence([
                SKAction.fadeOut(withDuration: 0.4),
                SKAction.removeFromParent()
            ])
            boxNumberLabel.run(fadeOutNumber)

            // Para değerini yavaşça göster
            let wait = SKAction.wait(forDuration: 0.3)
            let fadeInMoney = SKAction.fadeIn(withDuration: 0.8)
            let scaleUp = SKAction.sequence([
                SKAction.scale(to: 0.5, duration: 0),
                SKAction.scale(to: 1.2, duration: 0.4),
                SKAction.scale(to: 1.0, duration: 0.2)
            ])

            moneyLabel.run(SKAction.sequence([wait, SKAction.group([fadeInMoney, scaleUp])]))

            // Işık patlaması efekti
            self.createFullScreenExplosion(at: bigBox.position, value: playerBox.moneyValue.amount, in: revealOverlay)
        }

        // 4. Sonuç göster
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            // Overlay'i yavaşça kapat
            let fadeOut = SKAction.sequence([
                SKAction.wait(forDuration: 0.5),
                SKAction.fadeOut(withDuration: 0.5),
                SKAction.removeFromParent()
            ])
            revealOverlay.run(fadeOut)

            // Game over ekranını göster
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
                self?.showGameOverScreen(accepted: false)
            }
        }
    }

    private func createFullScreenExplosion(at position: CGPoint, value: Int, in parent: SKNode) {
        // Değere göre renk
        let color: UIColor = value >= 100_000 ? .red : .yellow
        let secondaryColor: UIColor = value >= 100_000 ? .orange : .white

        // Işık halkası
        for i in 0..<3 {
            let ring = SKShapeNode(circleOfRadius: 10)
            ring.fillColor = .clear
            ring.strokeColor = color
            ring.lineWidth = 8
            ring.position = position
            ring.zPosition = 5
            ring.alpha = 0.8
            parent.addChild(ring)

            let delay = Double(i) * 0.1
            let wait = SKAction.wait(forDuration: delay)
            let expand = SKAction.scale(to: 15, duration: 1.0)
            expand.timingMode = .easeOut
            let fadeOut = SKAction.fadeOut(withDuration: 1.0)
            let remove = SKAction.removeFromParent()

            ring.run(SKAction.sequence([wait, SKAction.group([expand, fadeOut]), remove]))
        }

        // Parçacıklar - daha fazla ve daha yavaş
        for _ in 0..<80 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 4...10))
            particle.fillColor = Bool.random() ? color : secondaryColor
            particle.strokeColor = .white
            particle.lineWidth = 2
            particle.position = position
            particle.zPosition = 8
            parent.addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 100...300)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: Double.random(in: 1.5...2.5))
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 2.0)
            let rotate = SKAction.rotate(byAngle: .pi * CGFloat.random(in: 2...6), duration: 2.0)
            let scale = SKAction.scale(to: 0, duration: 2.0)
            let group = SKAction.group([move, fade, rotate, scale])
            let remove = SKAction.removeFromParent()

            particle.run(SKAction.sequence([group, remove]))
        }
    }

    private func createMassiveExplosion(at position: CGPoint, value: Int) {
        let color: UIColor = value >= 100_000 ? .red : .yellow

        for _ in 0..<50 {
            let particle = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...8))
            particle.fillColor = color
            particle.strokeColor = .white
            particle.lineWidth = 2
            particle.position = boxContainer.convert(position, to: self)
            particle.zPosition = 200
            addChild(particle)

            let angle = CGFloat.random(in: 0...(2 * .pi))
            let distance = CGFloat.random(in: 80...150)
            let dx = cos(angle) * distance
            let dy = sin(angle) * distance

            let move = SKAction.moveBy(x: dx, y: dy, duration: 1.2)
            move.timingMode = .easeOut
            let fade = SKAction.fadeOut(withDuration: 1.2)
            let rotate = SKAction.rotate(byAngle: .pi * 4, duration: 1.2)
            let scale = SKAction.scale(to: 0, duration: 1.2)
            let group = SKAction.group([move, fade, rotate, scale])
            let remove = SKAction.removeFromParent()

            particle.run(SKAction.sequence([group, remove]))
        }
    }

    private func showGameOverScreen(accepted: Bool) {
        // Overlay
        let gameOverOverlay = SKNode()
        gameOverOverlay.zPosition = 200
        addChild(gameOverOverlay)

        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.9), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        gameOverOverlay.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.5))

        // Sonuç kutusu
        let resultBox = SKShapeNode(rectOf: CGSize(width: 400, height: 480), cornerRadius: 20)
        resultBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        resultBox.fillColor = SKColor(red: 0.1, green: 0.15, blue: 0.25, alpha: 1.0)
        resultBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        resultBox.lineWidth = 5
        gameOverOverlay.addChild(resultBox)

        // Başlık
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = 36
        titleLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.text = "game_over".localized
        titleLabel.position = CGPoint(x: 0, y: 180)
        resultBox.addChild(titleLabel)

        // Durum mesajı
        let statusLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        statusLabel.fontSize = 20
        statusLabel.fontColor = .white
        statusLabel.text = accepted ? "bank_accepted".localized : "box_opened".localized
        statusLabel.position = CGPoint(x: 0, y: 125)
        resultBox.addChild(statusLabel)

        // Kazanç başlık
        let winTitleLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        winTitleLabel.fontSize = 22
        winTitleLabel.fontColor = .white
        winTitleLabel.text = "your_winnings".localized
        winTitleLabel.position = CGPoint(x: 0, y: 70)
        resultBox.addChild(winTitleLabel)

        // Kazanç
        let winLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        winLabel.fontSize = 56
        winLabel.fontColor = .green
        winLabel.text = "₺0"
        winLabel.position = CGPoint(x: 0, y: 10)
        resultBox.addChild(winLabel)

        // Counter animasyonu
        animateCountUp(label: winLabel, to: gameState.totalWinnings, duration: 2.0)

        // Kutudaki gerçek değer
        if !accepted, let playerBox = gameState.playerBox {
            let realValueLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
            realValueLabel.fontSize = 18
            realValueLabel.fontColor = .white
            realValueLabel.text = "box_value".localized(arguments: playerBox.moneyValue.displayText)
            realValueLabel.position = CGPoint(x: 0, y: -50)
            resultBox.addChild(realValueLabel)
        }

        // Yeniden başlat
        let restartButton = createButton(
            text: "restart".localized,
            color: SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0),
            position: CGPoint(x: 0, y: -130),
            name: "restartButton",
            width: 240
        )
        resultBox.addChild(restartButton)

        // Paylaş butonu
        let shareButton = createButton(
            text: "share".localized,
            color: SKColor(red: 0.3, green: 0.5, blue: 0.9, alpha: 1.0),
            position: CGPoint(x: 0, y: -200),
            name: "shareButton",
            width: 240
        )
        resultBox.addChild(shareButton)

        // Animasyon
        resultBox.setScale(0)
        resultBox.run(SKAction.scale(to: 1.0, duration: 0.6))

        // Konfeti efekti
        createConfetti()
    }

    private func createConfetti() {
        for _ in 0..<60 {
            let colors: [UIColor] = [.red, .yellow, .green, .blue, .purple, .orange, .magenta, .cyan]
            let confetti = SKShapeNode(rectOf: CGSize(width: 10, height: 10), cornerRadius: 2)
            confetti.fillColor = colors.randomElement()!
            confetti.strokeColor = .white
            confetti.position = CGPoint(x: CGFloat.random(in: 0...size.width), y: size.height + 20)
            confetti.zPosition = 250
            addChild(confetti)

            let moveDown = SKAction.moveTo(y: -20, duration: Double.random(in: 3...6))
            let rotate = SKAction.rotate(byAngle: .pi * CGFloat.random(in: 4...8), duration: Double.random(in: 2...4))
            let sway = SKAction.sequence([
                SKAction.moveBy(x: 20, y: 0, duration: 0.5),
                SKAction.moveBy(x: -40, y: 0, duration: 1.0),
                SKAction.moveBy(x: 20, y: 0, duration: 0.5)
            ])
            let group = SKAction.group([moveDown, rotate, SKAction.repeatForever(sway)])
            let remove = SKAction.removeFromParent()

            confetti.run(SKAction.sequence([group, remove]))
        }
    }

    // MARK: - Helper Methods
    private func createButton(text: String, color: SKColor, position: CGPoint, name: String, width: CGFloat = 150) -> SKShapeNode {
        let button = SKShapeNode(rectOf: CGSize(width: width, height: 60), cornerRadius: 12)
        button.position = position
        button.fillColor = color
        button.strokeColor = .white
        button.lineWidth = 3
        button.name = name

        let label = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        label.fontSize = 20
        label.fontColor = .white
        label.text = text
        label.verticalAlignmentMode = .center
        label.isUserInteractionEnabled = false
        button.addChild(label)

        // Buton hover efekti
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.05, duration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.5)
        ])
        button.run(SKAction.repeatForever(pulse))

        return button
    }

    // MARK: - Menu Functions
    private func showSettingsMenu() {
        // Overlay oluştur
        let settingsOverlay = SKNode()
        settingsOverlay.zPosition = 150
        settingsOverlay.name = "settingsOverlay"
        addChild(settingsOverlay)

        // Karartma
        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.9), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        settingsOverlay.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        // iPhone için optimize edilmiş boyutlar
        let isIPhone = isPhoneDevice
        let visible = visibleSceneSize()
        let boxWidth: CGFloat = isIPhone ? min(max(280, visible.width * 0.72), visible.width * 0.88) : 400
        let boxHeight: CGFloat = isIPhone ? min(max(240, visible.height * 0.72), visible.height * 0.86) : 500

        // Ayarlar kutusu
        let settingsBox = SKShapeNode(rectOf: CGSize(width: boxWidth, height: boxHeight), cornerRadius: isIPhone ? 12 : 20)
        settingsBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        settingsBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        settingsBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        settingsBox.lineWidth = isIPhone ? 2.5 : 4
        settingsOverlay.addChild(settingsBox)

        // Başlık
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = isIPhone ? 20 : 32
        titleLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.text = "settings".localized
        titleLabel.position = CGPoint(x: 0, y: isIPhone ? (boxHeight/2 - 25) : 200)
        settingsBox.addChild(titleLabel)

        // Ses ayarı
        let soundLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        soundLabel.fontSize = isIPhone ? 14 : 20
        soundLabel.fontColor = .white
        soundLabel.text = "sound_effects".localized
        soundLabel.position = CGPoint(x: 0, y: isIPhone ? 50 : 120)
        settingsBox.addChild(soundLabel)

        // Ses butonu (açık/kapalı)
        let soundButton = createToggleButton(
            text: "on".localized,
            position: CGPoint(x: 0, y: isIPhone ? 22 : 80),
            name: "soundToggle"
        )
        settingsBox.addChild(soundButton)

        // Müzik ayarı
        let musicLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        musicLabel.fontSize = isIPhone ? 14 : 20
        musicLabel.fontColor = .white
        musicLabel.text = "background_music".localized
        musicLabel.position = CGPoint(x: 0, y: isIPhone ? -12 : 20)
        settingsBox.addChild(musicLabel)

        // Müzik butonu
        let musicButton = createToggleButton(
            text: "on".localized,
            position: CGPoint(x: 0, y: isIPhone ? -40 : -20),
            name: "musicToggle"
        )
        settingsBox.addChild(musicButton)

        // Geri butonu
        let backButton = createButton(
            text: "back".localized,
            color: SKColor(red: 0.9, green: 0.5, blue: 0.2, alpha: 1.0),
            position: CGPoint(x: 0, y: isIPhone ? -(boxHeight/2 - 24) : -120),
            name: "backFromSettings",
            width: isIPhone ? 120 : 200
        )
        settingsBox.addChild(backButton)

        // Animasyon
        settingsBox.setScale(0)
        settingsBox.run(SKAction.scale(to: 1.0, duration: 0.4))
    }

    private func showAboutScreen() {
        // Overlay oluştur
        let aboutOverlay = SKNode()
        aboutOverlay.zPosition = 150
        aboutOverlay.name = "aboutOverlay"
        addChild(aboutOverlay)

        // Karartma
        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.9), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        aboutOverlay.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        // iPhone için optimize edilmiş boyutlar
        let isIPhone = isPhoneDevice
        let visible = visibleSceneSize()
        let boxWidth: CGFloat = isIPhone ? min(max(300, visible.width * 0.78), visible.width * 0.92) : 450
        let boxHeight: CGFloat = isIPhone ? min(max(260, visible.height * 0.82), visible.height * 0.92) : 550

        // Hakkında kutusu
        let aboutBox = SKShapeNode(rectOf: CGSize(width: boxWidth, height: boxHeight), cornerRadius: isIPhone ? 15 : 20)
        aboutBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        aboutBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        aboutBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        aboutBox.lineWidth = isIPhone ? 2.5 : 4
        aboutOverlay.addChild(aboutBox)

        // Başlık
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = isIPhone ? 18 : 32
        titleLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.text = "about_title".localized
        titleLabel.position = CGPoint(x: 0, y: isIPhone ? (boxHeight/2 - 25) : 220)
        aboutBox.addChild(titleLabel)

        // Oyun adı
        let gameNameLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        gameNameLabel.fontSize = isIPhone ? 15 : 24
        gameNameLabel.fontColor = .white
        gameNameLabel.text = "game_name".localized
        gameNameLabel.position = CGPoint(x: 0, y: isIPhone ? 85 : 160)
        aboutBox.addChild(gameNameLabel)

        // Versiyon
        let versionLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        versionLabel.fontSize = isIPhone ? 12 : 18
        versionLabel.fontColor = .white
        versionLabel.text = "version".localized
        versionLabel.position = CGPoint(x: 0, y: isIPhone ? 65 : 120)
        aboutBox.addChild(versionLabel)

        // Açıklama
        let descriptionLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        descriptionLabel.fontSize = isIPhone ? 11 : 16
        descriptionLabel.fontColor = .white
        descriptionLabel.text = "game_description".localized
        descriptionLabel.numberOfLines = isIPhone ? 4 : 3
        descriptionLabel.preferredMaxLayoutWidth = isIPhone ? boxWidth - 25 : 400
        descriptionLabel.position = CGPoint(x: 0, y: isIPhone ? 15 : 40)
        aboutBox.addChild(descriptionLabel)

        // Geliştirici
        let developerLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        developerLabel.fontSize = isIPhone ? 11 : 16
        developerLabel.fontColor = .white
        developerLabel.text = "developer".localized
        developerLabel.position = CGPoint(x: 0, y: isIPhone ? -25 : -20)
        aboutBox.addChild(developerLabel)

        // Telif hakkı
        let copyrightLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
        copyrightLabel.fontSize = isIPhone ? 9 : 14
        copyrightLabel.fontColor = .white
        copyrightLabel.text = "copyright".localized
        copyrightLabel.position = CGPoint(x: 0, y: isIPhone ? -45 : -60)
        aboutBox.addChild(copyrightLabel)

        // Geri butonu
        let backButton = createButton(
            text: "back".localized,
            color: SKColor(red: 0.9, green: 0.5, blue: 0.2, alpha: 1.0),
            position: CGPoint(x: 0, y: isIPhone ? -(boxHeight/2 - 28) : -140),
            name: "backFromAbout",
            width: isIPhone ? 120 : 200
        )
        aboutBox.addChild(backButton)

        // Animasyon
        aboutBox.setScale(0)
        aboutBox.run(SKAction.scale(to: 1.0, duration: 0.4))
    }

    private func showLanguageSelection() {
        // Overlay oluştur
        let languageOverlay = SKNode()
        languageOverlay.zPosition = 150
        languageOverlay.name = "languageOverlay"
        addChild(languageOverlay)

        // Karartma
        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.9), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        languageOverlay.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        // iPhone için optimize edilmiş boyutlar
        let isIPhone = isPhoneDevice
        let visible = visibleSceneSize()
        let boxWidth: CGFloat = isIPhone ? min(max(280, visible.width * 0.72), visible.width * 0.88) : 400
        let boxHeight: CGFloat = isIPhone ? min(max(220, visible.height * 0.7), visible.height * 0.85) : 450

        // Dil seçimi kutusu
        let languageBox = SKShapeNode(rectOf: CGSize(width: boxWidth, height: boxHeight), cornerRadius: isIPhone ? 12 : 20)
        languageBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        languageBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        languageBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        languageBox.lineWidth = isIPhone ? 2.5 : 4
        languageOverlay.addChild(languageBox)

        // Başlık
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = isIPhone ? 22 : 32
        titleLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.text = "language".localized
        titleLabel.position = CGPoint(x: 0, y: isIPhone ? (boxHeight/2 - 25) : 170)
        languageBox.addChild(titleLabel)

        // Türkçe butonu
        let turkishButton = createLanguageButton(
            text: "Türkçe",
            isSelected: localizationManager.getCurrentLanguage() == .turkish,
            position: CGPoint(x: 0, y: isIPhone ? 40 : 80),
            name: "turkishLanguage"
        )
        languageBox.addChild(turkishButton)

        // İngilizce butonu
        let englishButton = createLanguageButton(
            text: "English",
            isSelected: localizationManager.getCurrentLanguage() == .english,
            position: CGPoint(x: 0, y: isIPhone ? -10 : 10),
            name: "englishLanguage"
        )
        languageBox.addChild(englishButton)

        // Geri butonu
        let backButton = createButton(
            text: "back".localized,
            color: SKColor(red: 0.9, green: 0.5, blue: 0.2, alpha: 1.0),
            position: CGPoint(x: 0, y: isIPhone ? -(boxHeight/2 - 30) : -100),
            name: "backFromLanguage",
            width: isIPhone ? 120 : 200
        )
        languageBox.addChild(backButton)

        // Animasyon
        languageBox.setScale(0)
        languageBox.run(SKAction.scale(to: 1.0, duration: 0.4))
    }

    private func createLanguageButton(text: String, isSelected: Bool, position: CGPoint, name: String) -> SKShapeNode {
        let isIPhone = isPhoneDevice
        let buttonWidth: CGFloat = isIPhone ? 220 : 250
        let buttonHeight: CGFloat = isIPhone ? 54 : 60
        let cornerRadius: CGFloat = isIPhone ? 10 : 12
        let button = SKShapeNode(rectOf: CGSize(width: buttonWidth, height: buttonHeight), cornerRadius: cornerRadius)
        button.position = position
        button.fillColor = isSelected ? SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0) : SKColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        button.strokeColor = .white
        button.lineWidth = isIPhone ? 2 : 3
        button.name = name

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = isIPhone ? 18 : 20
        label.fontColor = .white
        label.text = text
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.isUserInteractionEnabled = false
        button.addChild(label)

        // Hover efekti
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.03, duration: 0.9),
            SKAction.scale(to: 1.0, duration: 0.9)
        ])
        button.run(SKAction.repeatForever(pulse))

        return button
    }

    private func showThemeSelection() {
        // Overlay oluştur
        let themesOverlay = SKNode()
        themesOverlay.zPosition = 150
        themesOverlay.name = "themesOverlay"
        addChild(themesOverlay)

        // Karartma
        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.9), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        themesOverlay.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        // iPhone için optimize edilmiş boyutlar
        let isIPhone = isPhoneDevice
        let visible = visibleSceneSize()
        let boxWidth: CGFloat = isIPhone ? min(240, visible.width * 0.80) : 450
        let boxHeight: CGFloat = isIPhone ? min(260, visible.height * 0.80) : 600

        // Tema seçimi kutusu
        let themesBox = SKShapeNode(rectOf: CGSize(width: boxWidth, height: boxHeight), cornerRadius: isIPhone ? 12 : 20)
        themesBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        themesBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        themesBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        themesBox.lineWidth = isIPhone ? 2.5 : 4
        themesOverlay.addChild(themesBox)

        // Başlık
        let titleLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
        titleLabel.fontSize = isIPhone ? 17 : 32
        titleLabel.fontColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        titleLabel.text = "theme_selection".localized
        titleLabel.position = CGPoint(x: 0, y: isIPhone ? (boxHeight/2 - 20) : 250)
        themesBox.addChild(titleLabel)

        // Alt başlık - iPhone'da gösterme, yer kazanmak için
        if !isIPhone {
            let subtitleLabel = SKLabelNode(fontNamed: "AvenirNext-Medium")
            subtitleLabel.fontSize = 18
            subtitleLabel.fontColor = .white
            subtitleLabel.text = "select_theme".localized
            subtitleLabel.position = CGPoint(x: 0, y: 210)
            themesBox.addChild(subtitleLabel)
        }

        // Tema butonları
        let classicTheme = ("theme_classic".localized, ThemeType.classic)
        let darkTheme = ("theme_dark".localized, ThemeType.dark)
        let blueTheme = ("theme_blue".localized, ThemeType.blue)
        let greenTheme = ("theme_green".localized, ThemeType.green)
        let purpleTheme = ("theme_purple".localized, ThemeType.purple)
        let redTheme = ("theme_red".localized, ThemeType.red)
        let goldTheme = ("theme_gold".localized, ThemeType.gold)
        let oceanTheme = ("theme_ocean".localized, ThemeType.ocean)

        let themes = [
            classicTheme,
            darkTheme,
            blueTheme,
            greenTheme,
            purpleTheme,
            redTheme,
            goldTheme,
            oceanTheme
        ]

        let currentTheme = ThemeManager.shared.currentThemeType
        if isIPhone {
            // 2 sütunlu ızgara yerleşimi (dengeli boyutlar)
            let columns = 2
            let buttonHeight: CGFloat = 34
            let vSpacing: CGFloat = 12
            let buttonWidthIPhone: CGFloat = 140
            let columnSpacing: CGFloat = 16
            let halfGridWidth = (buttonWidthIPhone + columnSpacing) * 0.5
            let xPositions: [CGFloat] = [-halfGridWidth, halfGridWidth]
            let rows = Int(ceil(Double(themes.count) / Double(columns)))
            let totalGridHeight = CGFloat(rows) * buttonHeight + CGFloat(rows - 1) * vSpacing
            // Grid'i kutu içinde dikey olarak ortala (başlığın altında)
            let gridCenterY = 0.0
            let gridTopY = CGFloat(gridCenterY) + totalGridHeight / 2
            for (index, (title, themeType)) in themes.enumerated() {
                let row = index / columns
                let col = index % columns
                let y = gridTopY - CGFloat(row) * (buttonHeight + vSpacing)
                let x = xPositions[col]
                let isSelected = currentTheme == themeType
                let themeButton = createThemeButton(
                    text: title,
                    themeType: themeType,
                    isSelected: isSelected,
                    position: CGPoint(x: x, y: y),
                    isIPhone: true
                )
                themesBox.addChild(themeButton)
            }
        } else {
            // iPad ve büyük ekranlarda dikey liste
            let buttonHeight: CGFloat = 50
            let buttonSpacing: CGFloat = 10
            let startY: CGFloat = 150
            for (index, (title, themeType)) in themes.enumerated() {
                let isSelected = currentTheme == themeType
                let indexFloat = CGFloat(index)
                let buttonY = startY - indexFloat * (buttonHeight + buttonSpacing)
                let buttonPosition = CGPoint(x: 0, y: buttonY)
                let themeButton = createThemeButton(
                    text: title,
                    themeType: themeType,
                    isSelected: isSelected,
                    position: buttonPosition,
                    isIPhone: false
                )
                themesBox.addChild(themeButton)
            }
        }

        // Geri butonu
        let backButton = createButton(
            text: "back".localized,
            color: SKColor(red: 0.9, green: 0.5, blue: 0.2, alpha: 1.0),
            position: CGPoint(x: 0, y: isIPhone ? -(boxHeight/2 - 25) : -250),
            name: "backFromThemes",
            width: isIPhone ? 120 : 200
        )
        themesBox.addChild(backButton)

        // Animasyon
        themesBox.setScale(0)
        themesBox.run(SKAction.scale(to: 1.0, duration: 0.4))
    }

    private func createThemeButton(text: String, themeType: ThemeType, isSelected: Bool, position: CGPoint, isIPhone: Bool) -> SKShapeNode {
        let buttonWidth: CGFloat = isIPhone ? 140 : 350
        let buttonHeight: CGFloat = isIPhone ? 34 : 50
        let button = SKShapeNode(rectOf: CGSize(width: buttonWidth, height: buttonHeight), cornerRadius: isIPhone ? 7 : 12)
        button.position = position
        button.fillColor = isSelected ? SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0) : SKColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 1.0)
        button.strokeColor = .white
        button.lineWidth = isIPhone ? 1.5 : 3
        button.name = "theme_\(themeType.rawValue)"

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = isIPhone ? 12 : 18
        label.fontColor = .white
        label.text = text
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.isUserInteractionEnabled = false
        button.addChild(label)

        // Hover efekti - iPhone için minimal
        let pulseScale: CGFloat = isIPhone ? 1.02 : 1.05
        let pulseDuration: TimeInterval = isIPhone ? 1.0 : 0.8
        let pulse = SKAction.sequence([
            SKAction.scale(to: pulseScale, duration: pulseDuration),
            SKAction.scale(to: 1.0, duration: pulseDuration)
        ])
        button.run(SKAction.repeatForever(pulse))

        return button
    }

    private func applyThemeToCurrentScene() {
        let theme = ThemeManager.shared.currentTheme
        
        // Arka plan rengini güncelle
        if let background = children.first(where: { $0.zPosition == -10 }) as? SKSpriteNode {
            background.color = theme.backgroundColor
        }
        
        // Üst bar rengini güncelle
        if let titleBackground = topBar?.children.first as? SKShapeNode {
            titleBackground.fillColor = theme.topBarColor
        }
        
        // Alt bar rengini güncelle
        if let infoBox = bottomBar?.children.first as? SKShapeNode {
            infoBox.fillColor = theme.bottomBarColor
            infoBox.strokeColor = theme.accentColor
        }
        
        if let chip = instructionChip {
            chip.fillColor = theme.accentColor.withAlphaComponent(0.18)
            chip.strokeColor = theme.accentColor.withAlphaComponent(0.45)
        }
        
        if let hudBackground = hudBackgroundNode {
            hudBackground.strokeColor = theme.accentColor.withAlphaComponent(0.25)
        }
        
        updateInstructionChipLayout()
        
        // Para panellerini güncelle
        updateMoneyPanelsWithTheme(theme)
        
        // Kutuları güncelle
        updateBoxesWithTheme(theme)
        
        updateHUDTheme(theme)
    }
    
    private func updateMoneyPanelsWithTheme(_ theme: Theme) {
        // Sol para paneli
        for child in leftMoneyBoard.children {
            if let container = child as? SKShapeNode {
                container.fillColor = theme.moneyPanelColor
            }
        }
        
        // Sağ para paneli
        for child in rightMoneyBoard.children {
            if let container = child as? SKShapeNode {
                container.fillColor = theme.moneyPanelColor
            }
        }
    }
    
    private func updateBoxesWithTheme(_ theme: Theme) {
        for box in gameState.boxes {
            if let boxNode = box.node {
                // Ana kutu rengini güncelle
                if let bgLayer = boxNode.children.first as? SKShapeNode {
                    if box.isPlayerBox {
                        bgLayer.fillColor = theme.playerBoxColor
                    } else {
                        bgLayer.fillColor = theme.boxColor
                    }
                }
            }
        }
    }

    private func createToggleButton(text: String, position: CGPoint, name: String) -> SKShapeNode {
        let isIPhone = isPhoneDevice
        let width: CGFloat = isIPhone ? 120 : 120
        let height: CGFloat = isIPhone ? 42 : 50
        let cornerRadius: CGFloat = isIPhone ? 9 : 10
        let button = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: cornerRadius)
        button.position = position
        button.fillColor = SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
        button.strokeColor = .white
        button.lineWidth = isIPhone ? 1.6 : 2
        button.name = name

        let label = SKLabelNode(fontNamed: "AvenirNext-Bold")
        label.fontSize = isIPhone ? 16 : 18
        label.fontColor = .white
        label.text = text
        label.verticalAlignmentMode = .center
        label.isUserInteractionEnabled = false
        button.addChild(label)

        return button
    }

    private func exitGame() {
        // Uygulamadan çıkış onayı
        let exitOverlay = SKNode()
        exitOverlay.zPosition = 200
        exitOverlay.name = "exitOverlay"
        addChild(exitOverlay)

        // Karartma
        let darkOverlay = SKSpriteNode(color: SKColor(white: 0, alpha: 0.9), size: size)
        darkOverlay.position = CGPoint(x: size.width / 2, y: size.height / 2)
        darkOverlay.alpha = 0
        darkOverlay.isUserInteractionEnabled = false
        exitOverlay.addChild(darkOverlay)
        darkOverlay.run(SKAction.fadeIn(withDuration: 0.3))

        // Onay kutusu
        let confirmBox = SKShapeNode(rectOf: CGSize(width: 350, height: 200), cornerRadius: 20)
        confirmBox.position = CGPoint(x: size.width / 2, y: size.height / 2)
        confirmBox.fillColor = SKColor(red: 0.15, green: 0.2, blue: 0.35, alpha: 1.0)
        confirmBox.strokeColor = SKColor(red: 1.0, green: 0.84, blue: 0.0, alpha: 1.0)
        confirmBox.lineWidth = 4
        exitOverlay.addChild(confirmBox)

        // Soru
        let questionLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
        questionLabel.fontSize = 20
        questionLabel.fontColor = .white
        questionLabel.text = "exit_confirmation".localized
        questionLabel.numberOfLines = 2
        questionLabel.position = CGPoint(x: 0, y: 30)
        confirmBox.addChild(questionLabel)

        // Evet butonu
        let yesButton = createButton(
            text: "yes".localized,
            color: SKColor(red: 0.9, green: 0.3, blue: 0.3, alpha: 1.0),
            position: CGPoint(x: -70, y: -40),
            name: "confirmExit",
            width: 120
        )
        confirmBox.addChild(yesButton)

        // Hayır butonu
        let noButton = createButton(
            text: "no".localized,
            color: SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0),
            position: CGPoint(x: 70, y: -40),
            name: "cancelExit",
            width: 120
        )
        confirmBox.addChild(noButton)

        // Animasyon
        confirmBox.setScale(0)
        confirmBox.run(SKAction.scale(to: 1.0, duration: 0.4))
    }

    private func toggleSound(node: SKNode) {
        guard let button = node as? SKShapeNode ?? node.parent as? SKShapeNode else { return }
        guard let label = button.children.first as? SKLabelNode else { return }
        
        if label.text == "on".localized {
            label.text = "off".localized
            button.fillColor = SKColor(red: 0.8, green: 0.3, blue: 0.3, alpha: 1.0)
            // Ses efektlerini kapat
        } else {
            label.text = "on".localized
            button.fillColor = SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
            // Ses efektlerini aç
        }
        
        // Buton animasyonu
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        button.run(pulse)
    }

    private func toggleMusic(node: SKNode) {
        guard let button = node as? SKShapeNode ?? node.parent as? SKShapeNode else { return }
        guard let label = button.children.first as? SKLabelNode else { return }
        
        if label.text == "on".localized {
            label.text = "off".localized
            button.fillColor = SKColor(red: 0.8, green: 0.3, blue: 0.3, alpha: 1.0)
            // Müziği kapat
        } else {
            label.text = "on".localized
            button.fillColor = SKColor(red: 0.2, green: 0.8, blue: 0.4, alpha: 1.0)
            // Müziği aç
        }
        
        // Buton animasyonu
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.1, duration: 0.1),
            SKAction.scale(to: 1.0, duration: 0.1)
        ])
        button.run(pulse)
    }

    private func restartGame() {
        // Sahneyi temizle
        removeAllChildren()

        // Yeniden başlat
        setupBackground()
        gameState.reset()
        moneyLabels.removeAll()
        setupUI()
        showMainMenu()
    }
}
