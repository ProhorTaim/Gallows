import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tag(0)
                .tabItem { Label("Главная", systemImage: "house.fill") }
            AchievementsView()
                .tag(1)
                .tabItem { Label("Достижения", systemImage: "medal.fill") }
            RatingView()
                .tag(2)
                .tabItem { Label("Рейтинг", systemImage: "list.number") }
        }
    }
}
