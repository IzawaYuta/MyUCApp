
import Foundation

// MARK: - 服用の記録と在庫

extension TakingMedicationModel {
    
    /// 服用量を変えるときに、在庫を合わせる。
    /// 服用量を書き換える「前」に呼ぶ(いまの服用量との差を使うため)。
    ///
    /// - 増やしたとき: 増やした分を、在庫から減らす(足りないときは、在庫の分だけ)。
    /// - 減らしたとき: 実際に減らした量が、新しい服用量より多い分だけ、在庫に戻す。
    ///
    /// - Returns: 在庫が、残量以下になったとき true(在庫アラートの通知が必要)。
    @discardableResult
    func adjustStock(toNewAmount newAmount: Double) -> Bool {
        
        guard let medication else { return false }
        
        if newAmount > doseAmount {
            
            let consumption = medication.consumeStock(newAmount - doseAmount)
            stockDeductedAmount += consumption.deducted
            return consumption.becameLow
            
        } else if newAmount < doseAmount {
            
            let newDeducted = min(stockDeductedAmount, newAmount)
            medication.restoreStock(stockDeductedAmount - newDeducted)
            stockDeductedAmount = newDeducted
        }
        
        return false
    }
    
    /// 記録を削除するときに、実際に減らした量だけ、在庫に戻す
    func restoreStockForDeletion() {
        medication?.restoreStock(stockDeductedAmount)
    }
}
