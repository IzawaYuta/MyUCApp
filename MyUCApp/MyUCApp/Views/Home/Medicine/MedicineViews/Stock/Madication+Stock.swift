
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
    
    /// 在庫を戻す(服用の記録を削除したときや、服用量を減らしたとき)。
    /// 在庫管理がオフのときは、何もしない。
    func restoreStock(_ amount: Double) {
        
        guard isStockManagementEnabled, let current = stockAmount else { return }
        
        stockAmount = current + max(amount, 0)
    }
}
