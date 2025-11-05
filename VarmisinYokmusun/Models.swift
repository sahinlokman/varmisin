import Foundation
import SpriteKit

// MARK: - Money Value Model
struct MoneyValue {
    let amount: Int
    let displayText: String
    var isRevealed: Bool = false

    init(amount: Int) {
        self.amount = amount
        self.displayText = Self.formatMoney(amount)
    }

    static func formatMoney(_ amount: Int) -> String {
        if amount >= 1_000_000 {
            return "₺\(amount / 1_000_000)M"
        } else if amount >= 1_000 {
            let k = amount / 1_000
            return "₺\(k)K"
        } else {
            return "₺\(amount)"
        }
    }
}

// MARK: - Box Model
class Box {
    let id: Int
    var moneyValue: MoneyValue
    var isPlayerBox: Bool = false
    var isOpened: Bool = false
    var node: SKSpriteNode?
    var labelNode: SKLabelNode?

    init(id: Int, moneyValue: MoneyValue) {
        self.id = id
        self.moneyValue = moneyValue
    }
}

// MARK: - Game State
enum GamePhase {
    case initial           // Oyun başlangıcı
    case selectingPlayerBox // Oyuncu kutusunu seçiyor
    case openingBoxes      // Kutular açılıyor
    case bankOffer         // Banka teklifi sunuluyor
    case finalSwap         // Son 2 kutu - değiştirme teklifi
    case gameOver          // Oyun bitti
}

class GameState {
    // Para değerleri (TL cinsinden)
    static let moneyValues: [Int] = [
        1, 2, 5, 10, 25, 50, 75, 100,
        200, 300, 400, 500, 750, 1_000,
        2_500, 5_000, 10_000, 25_000, 50_000,
        75_000, 100_000, 250_000, 500_000, 750_000,
        1_000_000, 2_000_000
    ]

    // Tur başına açılacak kutu sayıları
    static let boxesPerRound: [Int] = [6, 5, 4, 3, 2, 1, 1, 1, 1]

    var boxes: [Box] = []
    var playerBox: Box?
    var currentRound: Int = 0
    var boxesToOpenThisRound: Int = 0
    var boxesOpenedInCurrentRound: Int = 0
    var currentPhase: GamePhase = .initial
    var lastBankOffer: Int = 0
    var totalWinnings: Int = 0

    init() {
        setupBoxes()
    }

    private func setupBoxes() {
        // Para değerlerini karıştır
        var shuffledValues = GameState.moneyValues.shuffled()

        // 26 kutu oluştur
        for i in 0..<26 {
            let moneyValue = MoneyValue(amount: shuffledValues[i])
            let box = Box(id: i + 1, moneyValue: moneyValue)
            boxes.append(box)
        }
    }

    func getRemainingValues() -> [MoneyValue] {
        return boxes
            .filter { !$0.isOpened && !$0.isPlayerBox }
            .map { $0.moneyValue }
    }

    func getAllMoneyValues() -> [MoneyValue] {
        return boxes.map { $0.moneyValue }
    }

    func calculateBankOffer() -> Int {
        let remainingBoxes = boxes.filter { !$0.isOpened }
        guard !remainingBoxes.isEmpty else { return 0 }

        let total = remainingBoxes.reduce(0) { $0 + $1.moneyValue.amount }
        let average = total / remainingBoxes.count

        // Risk faktörü: 0.6 - 0.8 arası
        let riskFactor = 0.6 + Double.random(in: 0...0.2)

        // Tur ilerledikçe teklif biraz daha cömert olabilir
        let roundBonus = Double(currentRound) * 0.02
        let finalFactor = min(riskFactor + roundBonus, 0.85)

        return Int(Double(average) * finalFactor)
    }

    func startNewRound() {
        // currentRound 1-based olduğu için array index için -1 yapıyoruz
        let roundIndex = currentRound - 1
        guard roundIndex >= 0 && roundIndex < GameState.boxesPerRound.count else {
            print("⚠️ startNewRound: Invalid round index \(roundIndex)")
            return
        }

        boxesToOpenThisRound = GameState.boxesPerRound[roundIndex]
        boxesOpenedInCurrentRound = 0
        currentPhase = .openingBoxes
        print("🎯 Round \(currentRound) started: opening \(boxesToOpenThisRound) boxes")
    }

    func getUnopenedBoxes() -> [Box] {
        return boxes.filter { !$0.isOpened && !$0.isPlayerBox }
    }

    func getRemainingBoxCount() -> Int {
        return boxes.filter { !$0.isOpened }.count
    }

    func reset() {
        boxes.removeAll()
        setupBoxes()
        playerBox = nil
        currentRound = 0
        boxesToOpenThisRound = 0
        boxesOpenedInCurrentRound = 0
        currentPhase = .initial
        lastBankOffer = 0
        totalWinnings = 0
    }
}
