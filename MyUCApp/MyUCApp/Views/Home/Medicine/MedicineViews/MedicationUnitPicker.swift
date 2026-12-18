
import SwiftUI
import SwiftData

// MARK: - 単位選択メニュー

/// 全お薬で共通の単位の一覧(MedicationUnit)から、単位を選びます。
/// 選んだ単位は id で持ちます(単位が削除されても、画面が壊れないようにするため)。
struct MedicationUnitPicker: View {
    
    @Binding var selectedUnitID: UUID?
    
    /// 単位の背景の左右の余白
    var horizontalPadding: CGFloat = 12
    
    @Query(sort: \MedicationUnit.sortOrder) private var units: [MedicationUnit]
    
    @State private var showUnitSheet = false
    
    init(selectedUnitID: Binding<UUID?>, horizontalPadding: CGFloat = 12) {
        _selectedUnitID = selectedUnitID
        self.horizontalPadding = horizontalPadding
    }
    
    /// 選ばれている単位。見つからないとき(削除された場合など)は、先頭の単位にする
    private var selectedUnit: MedicationUnit? {
        units.first { $0.id == selectedUnitID } ?? units.first
    }
    
    var body: some View {
        
        Menu {
            menuItems
        } label: {
            menuLabel
        }
        .sheet(isPresented: $showUnitSheet) {
            MedicationUnitEditView(selectedUnitID: $selectedUnitID)
        }
    }
    
    // MARK: - メニュー内容
    
    @ViewBuilder
    private var menuItems: some View {
        
        ForEach(units) { unit in
            
            Button {
                selectedUnitID = unit.id
            } label: {
                
                if unit.id == selectedUnit?.id {
                    Label(unit.name, systemImage: "checkmark")
                } else {
                    Text(unit.name)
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
            
            Text(selectedUnit?.name ?? "")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.primaryText)
            
            Image(systemName: "chevron.down")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.secondaryText)
        }
        .fixedSize()
        .padding(.horizontal, horizontalPadding)
        .frame(height: 56)
        .chipBackground()
    }
}

// MARK: - 単位編集画面

struct MedicationUnitEditView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @Binding var selectedUnitID: UUID?
    
    @Query(sort: \MedicationUnit.sortOrder) private var units: [MedicationUnit]
    
    @State private var newUnit = ""
    
    private var trimmedNewUnit: String {
        newUnit.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var canAdd: Bool {
        !trimmedNewUnit.isEmpty
        && !units.contains { $0.name == trimmedNewUnit }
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
                
                ForEach(units) { unit in
                    unitRow(unit)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
    }
    
    private func unitRow(_ unit: MedicationUnit) -> some View {
        
        HStack(spacing: 12) {
            
            MedicationUnitNameField(
                unit: unit.name,
                units: units.map(\.name)
            ) { newName in
                unit.name = newName
            }
            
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
        
        let nextSortOrder = (units.map(\.sortOrder).max() ?? -1) + 1
        let unit = MedicationUnit(name: trimmedNewUnit, sortOrder: nextSortOrder)
        
        modelContext.insert(unit)
        selectedUnitID = unit.id
        newUnit = ""
    }
    
    // MARK: - 削除
    
    /// 使っているお薬の単位は、残った単位の先頭に置き換わる。最後の1つは削除できない。
    private func deleteUnit(_ unit: MedicationUnit) {
        
        guard units.count > 1 else { return }
        
        // 削除したあとの unit には触れないので、先に id を取り出しておく
        let deletedID = unit.id
        let replacementID = units.first { $0.id != deletedID }?.id
        
        do {
            try modelContext.deleteMedicationUnit(unit)
        } catch {
            return
        }
        
        if selectedUnitID == deletedID {
            selectedUnitID = replacementID
        }
    }
}

// MARK: - 単位の名前の入力欄

private struct MedicationUnitNameField: View {
    
    let unit: String
    let units: [String]
    let onRename: (String) -> Void
    
    @State private var text: String
    @FocusState private var isFocused: Bool
    
    init(
        unit: String,
        units: [String],
        onRename: @escaping (String) -> Void
    ) {
        self.unit = unit
        self.units = units
        self.onRename = onRename
        _text = State(initialValue: unit)
    }
    
    var body: some View {
        
        TextField("単位", text: $text)
            .font(.system(size: 15))
            .foregroundStyle(Theme.primaryText)
            .padding(.horizontal, 16)
            .frame(height: 52)
            .chipBackground()
            .focused($isFocused)
            .onSubmit {
                commit()
            }
            .onChange(of: isFocused) { _, isFocused in
                if !isFocused { commit() }
            }
    }
    
    /// 入力の確定時に、空欄や重複なら元の名前に戻す
    private func commit() {
        
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let isDuplicate = trimmed != unit && units.contains(trimmed)
        
        guard !trimmed.isEmpty, !isDuplicate else {
            text = unit
            return
        }
        
        text = trimmed
        
        if trimmed != unit {
            onRename(trimmed)
        }
    }
}

// MARK: - Preview

#Preview("単位ピッカー") {
    MedicationUnitPickerPreview()
        .modelContainer(makeUnitPreviewContainer())
}

func makeUnitPreviewContainer() -> ModelContainer {
    
    let container = try! ModelContainer(
        for: Medication.self, MedicationUnit.self, MedicationReminder.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    
    for (index, name) in MedicationUnit.defaultNames.enumerated() {
        container.mainContext.insert(MedicationUnit(name: name, sortOrder: index))
    }
    
    return container
}

private struct MedicationUnitPickerPreview: View {
    
    @State private var selectedUnitID: UUID?
    
    var body: some View {
        MedicationUnitPicker(selectedUnitID: $selectedUnitID)
            .padding()
    }
}
