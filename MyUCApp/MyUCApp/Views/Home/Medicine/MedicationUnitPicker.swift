
import SwiftUI

// MARK: - 単位選択メニュー

struct MedicationUnitPicker: View {
    
    @Binding var selectedUnit: String
    @Binding var units: [String]
    
    @State private var showUnitSheet = false
    
    var body: some View {
        
        Menu {
            menuItems
        } label: {
            menuLabel
        }
        .sheet(isPresented: $showUnitSheet) {
            MedicationUnitEditView(
                units: $units,
                selectedUnit: $selectedUnit
            )
        }
    }
    
    // MARK: - メニュー内容
    
    @ViewBuilder
    private var menuItems: some View {
        
        ForEach(units, id: \.self) { unit in
            
            Button {
                selectedUnit = unit
            } label: {
                
                if selectedUnit == unit {
                    Label(unit, systemImage: "checkmark")
                } else {
                    Text(unit)
                }
            }
        }
        
        Divider()
        
        Button {
            showUnitSheet = true
        } label: {
            Label("単位を編集", systemImage: "pencil")
        }
    }
    
    // MARK: - メニューのラベル
    
    private var menuLabel: some View {
        
        HStack(spacing: 6) {
            
            Text(selectedUnit)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.primaryText)
            
            Image(systemName: "chevron.down")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.secondaryText)
        }
        .fixedSize()
        .padding(.horizontal, 12)
        .frame(height: 56)
        .chipBackground()
    }
}

// MARK: - 単位編集画面

struct MedicationUnitEditView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @Binding var units: [String]
    @Binding var selectedUnit: String
    
    @State private var newUnit = ""
    
    private var trimmedNewUnit: String {
        newUnit.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var canAdd: Bool {
        !trimmedNewUnit.isEmpty && !units.contains(trimmedNewUnit)
    }
    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 16) {
                addUnitRow
                unitList
            }
            .background(Theme.card.ignoresSafeArea())
            .navigationTitle("単位の編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .topBarTrailing) {
                    
                    Button("完了") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.accent)
                }
            }
        }
    }
    
    // MARK: - 単位追加
    
    private var addUnitRow: some View {
        
        HStack(spacing: 10) {
            
            TextField("単位を入力", text: $newUnit)
                .font(.system(size: 15))
                .padding(14)
                .chipBackground(cornerRadius: 12)
                .onSubmit {
                    addUnit()
                }
            
            Button {
                addUnit()
            } label: {
                
                Text("追加")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(
                        Theme.accent,
                        in: RoundedRectangle(cornerRadius: 12)
                    )
            }
            .disabled(!canAdd)
            .opacity(canAdd ? 1 : 0.5)
        }
        .padding(.horizontal, 18)
        .padding(.top, 16)
    }
    
    // MARK: - 単位一覧
    
    private var unitList: some View {
        
        ScrollView {
            
            VStack(spacing: 10) {
                
                ForEach(units, id: \.self) { unit in
                    unitRow(unit)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
    }
    
    private func unitRow(_ unit: String) -> some View {
        
        HStack(spacing: 12) {
            
            Text(unit)
                .font(.system(size: 15))
                .foregroundStyle(Theme.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .frame(height: 52)
                .chipBackground()
            
            Button(role: .destructive) {
                deleteUnit(unit)
            } label: {
                
                Image(systemName: "trash")
                    .font(.system(size: 15))
                    .foregroundStyle(.red)
                    .frame(width: 52, height: 52)
                    .chipBackground()
            }
            .buttonStyle(.plain)
            .disabled(units.count <= 1)
            .opacity(units.count <= 1 ? 0.5 : 1)
        }
    }
    
    // MARK: - 追加
    
    private func addUnit() {
        
        guard canAdd else { return }
        
        units.append(trimmedNewUnit)
        selectedUnit = trimmedNewUnit
        newUnit = ""
    }
    
    // MARK: - 削除
    
    private func deleteUnit(_ unit: String) {
        
        guard units.count > 1 else { return }
        
        units.removeAll { $0 == unit }
        
        if selectedUnit == unit {
            selectedUnit = units.first ?? ""
        }
    }
}

// MARK: - Preview

#Preview("単位編集") {
    MedicationUnitEditPreview()
}

private struct MedicationUnitEditPreview: View {
    
    @State private var units = ["錠", "包", "個", "ml", "mg", "g", "滴"]
    @State private var selectedUnit = "錠"
    
    var body: some View {
        MedicationUnitEditView(
            units: $units,
            selectedUnit: $selectedUnit
        )
    }
}
