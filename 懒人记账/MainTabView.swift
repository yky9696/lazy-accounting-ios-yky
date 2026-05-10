import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    @StateObject private var expenseViewModel = ExpenseViewModel()

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationView {
                HomeView()
            }
            .tabItem {
                Label("首页", systemImage: "house.fill")
            }
            .tag(0)

            NavigationView {
                InputView(selectedTab: $selectedTab)
            }
            .tabItem {
                Label("记一笔", systemImage: "plus.circle.fill")
            }
            .tag(1)

            NavigationView {
                RecordListView()
            }
            .tabItem {
                Label("记录", systemImage: "list.clipboard.fill")
            }
            .tag(2)

            NavigationView {
                StatisticsView()
            }
            .tabItem {
                Label("统计", systemImage: "chart.pie.fill")
            }
            .tag(3)

            NavigationView {
                SettingsView()
            }
            .tabItem {
                Label("设置", systemImage: "gearshape.fill")
            }
            .tag(4)
        }
        .environmentObject(expenseViewModel)
        .tint(Color.appPrimary)
        .onAppear {
            let bgColor = UIColor(Color.appBackground)

            let tabBarAppearance = UITabBarAppearance()
            tabBarAppearance.configureWithOpaqueBackground()
            tabBarAppearance.backgroundColor = bgColor
            tabBarAppearance.shadowColor = UIColor(Color.appBorder)
            UITabBar.appearance().standardAppearance = tabBarAppearance
            UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance

            let navBarAppearance = UINavigationBarAppearance()
            navBarAppearance.configureWithOpaqueBackground()
            navBarAppearance.backgroundColor = bgColor
            navBarAppearance.shadowColor = UIColor(Color.appBorder)
            navBarAppearance.titleTextAttributes = [.foregroundColor: UIColor(Color.appText)]
            navBarAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(Color.appText)]
            UINavigationBar.appearance().standardAppearance = navBarAppearance
            UINavigationBar.appearance().scrollEdgeAppearance = navBarAppearance
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environment(\.managedObjectContext, PersistenceController.preview.viewContext)
    }
}
