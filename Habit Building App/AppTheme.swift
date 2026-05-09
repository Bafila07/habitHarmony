import UIKit

enum AppTheme {
    static let lightGreen = UIColor(hex: "#BDDCA6")
    static let primaryGreen = UIColor(hex: "#7ACC4A")
    static let darkGreen = UIColor(hex: "#055447")

    static let background = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.04, green: 0.08, blue: 0.07, alpha: 1.0)
            : UIColor(red: 0.97, green: 0.99, blue: 0.96, alpha: 1.0)
    }

    static let groupedBackground = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.06, green: 0.10, blue: 0.09, alpha: 1.0)
            : UIColor(red: 0.94, green: 0.98, blue: 0.92, alpha: 1.0)
    }

    static let cardBackground = UIColor { trait in
        trait.userInterfaceStyle == .dark
            ? UIColor(red: 0.08, green: 0.13, blue: 0.12, alpha: 1.0)
            : UIColor.white
    }

    static let softGreenBackground = UIColor(hex: "#EEF7E9")
    static let cardBorder = UIColor(hex: "#DDEDD2")
    static let mutedText = UIColor.secondaryLabel

    static let success = primaryGreen
    static let warning = UIColor(red: 0.88, green: 0.58, blue: 0.12, alpha: 1.0)
    static let danger = UIColor(red: 0.82, green: 0.20, blue: 0.20, alpha: 1.0)
    static let neutral = UIColor(red: 0.56, green: 0.60, blue: 0.58, alpha: 1.0)

    static let chartPalette = [
        darkGreen,
        primaryGreen,
        lightGreen
    ]

    static func softTint(_ color: UIColor, alpha: CGFloat = 0.14) -> UIColor {
        color.withAlphaComponent(alpha)
    }

    static func progressColor(for percent: Double) -> UIColor {
        switch percent {
        case 80...100:
            return primaryGreen
        case 50..<80:
            return darkGreen
        case 1..<50:
            return warning
        default:
            return neutral
        }
    }

    static func applyGlobalAppearance() {
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.backgroundColor = cardBackground
        navAppearance.shadowColor = cardBorder
        navAppearance.titleTextAttributes = [.foregroundColor: darkGreen]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: darkGreen]

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
        UINavigationBar.appearance().tintColor = darkGreen

        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithDefaultBackground()
        tabAppearance.backgroundColor = cardBackground
        tabAppearance.shadowColor = cardBorder
        tabAppearance.stackedLayoutAppearance.selected.iconColor = darkGreen
        tabAppearance.stackedLayoutAppearance.selected.titleTextAttributes = [.foregroundColor: darkGreen]
        tabAppearance.stackedLayoutAppearance.normal.iconColor = UIColor.secondaryLabel
        tabAppearance.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.secondaryLabel]

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
        UITabBar.appearance().tintColor = darkGreen
        UITabBar.appearance().unselectedItemTintColor = UIColor.secondaryLabel

        UIBarButtonItem.appearance().tintColor = darkGreen
        UISwitch.appearance().onTintColor = primaryGreen
        UIProgressView.appearance().progressTintColor = primaryGreen
    }
}
