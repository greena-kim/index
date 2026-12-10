import SwiftUI

struct EventListView: View {
    @Environment(EventsModel.self) private var model
    @State private var editing: DDayEvent?
    @State private var isAdding = false
    @State private var now = Date.now

    var body: some View {
        NavigationStack {
            Group {
                if model.events.isEmpty {
                    ContentUnavailableView {
                        Label("디데이가 없어요", systemImage: "calendar.badge.plus")
                    } description: {
                        Text("+ 버튼으로 첫 디데이를 추가하고\n홈 화면에 위젯을 올려보세요.")
                    } actions: {
                        Button("디데이 추가") { isAdding = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(model.events) { event in
                            EventCard(event: event, now: now)
                                .contentShape(Rectangle())
                                .onTapGesture { editing = event }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        }
                        .onDelete(perform: model.delete)
                        .onMove(perform: model.move)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("디데이")
            .toolbar {
                if !model.events.isEmpty {
                    ToolbarItem(placement: .topBarLeading) { EditButton() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { isAdding = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $isAdding) {
                EventEditorView(event: DDayEvent(title: "", date: .now)) { model.upsert($0) }
            }
            .sheet(item: $editing) { event in
                EventEditorView(event: event, isNew: false) { model.upsert($0) }
            }
            // 자정이 지나면 목록 숫자 갱신
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
                now = .now
            }
        }
    }
}

struct EventCard: View {
    let event: DDayEvent
    var now: Date = .now

    var body: some View {
        HStack(spacing: 14) {
            Text(event.emoji)
                .font(.system(size: 34))
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title.isEmpty ? "제목 없음" : event.title)
                    .font(.headline)
                Text(DDayCalculator.dateText(for: event, now: now))
                    .font(.caption)
                    .opacity(0.85)
            }
            Spacer()
            Text(DDayCalculator.label(for: event, now: now))
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .monospacedDigit()
        }
        .foregroundStyle(.white)
        .padding(18)
        .background(event.theme.gradient, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }
}
