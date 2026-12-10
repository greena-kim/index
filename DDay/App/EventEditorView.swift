import SwiftUI

struct EventEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @State var event: DDayEvent
    var isNew = true
    var onSave: (DDayEvent) -> Void

    private let emojis = ["📅", "🎉", "🎂", "💖", "✈️", "📚", "💍", "🎄", "🏃", "👶", "🎓", "⭐️"]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    EventCard(event: event)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section("기본 정보") {
                    TextField("제목 (예: 여행 가는 날)", text: $event.title)
                    DatePicker("날짜", selection: $event.date, displayedComponents: .date)
                        .environment(\.locale, Locale(identifier: "ko_KR"))
                }

                Section("계산 방식") {
                    Picker("방식", selection: $event.mode) {
                        ForEach(DDayMode.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    if event.mode == .countdown {
                        Toggle("매년 반복 (생일·기념일)", isOn: $event.repeatsYearly)
                    } else {
                        Text("선택한 날짜를 1일로 세요.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("이모지") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                        ForEach(emojis, id: \.self) { e in
                            Text(e)
                                .font(.title2)
                                .frame(width: 44, height: 44)
                                .background(event.emoji == e ? Color.accentColor.opacity(0.2) : .clear,
                                            in: Circle())
                                .onTapGesture { event.emoji = e }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Section("색상") {
                    HStack {
                        ForEach(DDayTheme.allCases) { theme in
                            Circle()
                                .fill(theme.gradient)
                                .frame(width: 36, height: 36)
                                .overlay {
                                    if event.theme == theme {
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .onTapGesture { event.theme = theme }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(isNew ? "새 디데이" : "디데이 편집")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        event.title = event.title.trimmingCharacters(in: .whitespaces)
                        onSave(event)
                        dismiss()
                    }
                    .disabled(event.title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
