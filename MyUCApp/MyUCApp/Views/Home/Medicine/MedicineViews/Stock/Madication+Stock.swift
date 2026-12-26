
import Foundation

// MARK: - 在庫の計算

/// 在庫を減らした結果
struct StockConsumption {
    
    /// 実際に、在庫から減らした量(在庫が足りないときは、服用量より少ない)
    let deducted: Double
    
    /// この操作で、在庫が、残量以下になったか(減らす前は、残量より多かった)
    let becameLow: Bool
}

extension Medication {
    
    /// 在庫が、通知する残量以下か(在庫管理と在庫アラートが、どちらもオンのときだけ)
    var isStockLow: Bool {
        
        guard isStockManagementEnabled,
              isStockAlertEnabled,
              let stockAmount,
              let stockAlertAmount
        else { return false }
        
        return stockAmount <= stockAlertAmount
    }
    
    /// 服用した分を、在庫から減らす。在庫管理がオフのときは、何もしない(0 を返す)。
    /// 在庫は 0 より小さくならない。足りないときは、在庫の分だけ減らす。
    ///
    /// `becameLow` が true のときに、在庫アラートの通知を出す。
    @discardableResult
    func consumeStock(_ amount: Double) -> StockConsumption {
        
        guard isStockManagementEnabled, let current = stockAmount else {
            return StockConsumption(deducted: 0, becameLow: false)
        }
        
        let wasLow = isStockLow
        let deducted = min(max(amount, 0), current)
        stockAmount = current - deducted
        
        return StockConsumption(deducted: deducted, becameLow: !wasLow && isStockLow)
    }
    
    /// 在庫を補充する(お薬を買い足したときなど)。在庫管理がオフのときは、何もしない。
    func addStock(_ amount: Double) {
        
        guard isStockManagementEnabled, let current = stockAmount else { return }
        
        stockAmount = current + max(amount, 0)
    }
    
    /// 在庫を戻す(服用の記録を削除したときや、服用量を減らしたとき)。
    /// 在庫管理がオフのときは、何もしない。
    func restoreStock(_ amount: Double) {
        
        guard isStockManagementEnabled, let current = stockAmount else { return }
        
        stockAmount = current + max(amount, 0)
    }
}

// MARK: - 在庫が足りないときの確認

extension Medication {
    
    /// 服用しようとしている量に対して、在庫が足りないか(在庫管理がオンのときだけ)
    func isStockShort(for amount: Double) -> Bool {
        
        guard isStockManagementEnabled else { return false }
        
        return amount > (stockAmount ?? 0)
    }
    
    /// 在庫が足りないことを伝える、1行の説明。
    /// 例: "ペンタサ錠:在庫 1錠、服用 2錠" / "ペンタサ錠:在庫がありません(服用 2錠)"
    func stockShortageDescription(for amount: Double, label: String = "服用") -> String {
        
        let unitName = stockUnit?.name ?? ""
        let stock = stockAmount ?? 0
        let needed = Medication.doseText(amount: amount, unitName: unitName)
        
        if stock <= 0 {
            return "\(name):在庫がありません(\(label) \(needed))"
        }
        
        let stockText = Medication.doseText(amount: stock, unitName: unitName)
        return "\(name):在庫 \(stockText)、\(label) \(needed)"
    }
}
