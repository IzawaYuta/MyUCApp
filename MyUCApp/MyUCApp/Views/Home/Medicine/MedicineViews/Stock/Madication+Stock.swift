
import Foundation

// MARK: - 在庫の計算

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
    
    /// 服用した分を、在庫から減らす。在庫管理がオフのときは、何もしない。
    /// 在庫は 0 より小さくならない。
    ///
    /// - Returns: この操作で、在庫が、残量以下になった(減らす前は、残量より多かった)とき true。
    ///   true のときに、在庫アラートの通知を出す。
    @discardableResult
    func consumeStock(_ amount: Double) -> Bool {
        
        guard isStockManagementEnabled, let current = stockAmount else { return false }
        
        let wasLow = isStockLow
        stockAmount = max(0, current - amount)
        
        return !wasLow && isStockLow
    }
    
    /// 在庫を戻す(服用の記録を削除したときや、服用量を減らしたとき)。
    /// 在庫管理がオフのときは、何もしない。
    func restoreStock(_ amount: Double) {
        
        guard isStockManagementEnabled, let current = stockAmount else { return }
        
        stockAmount = current + amount
    }
}
