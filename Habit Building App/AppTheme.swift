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
            ? UIColor(red: 0.04, green: 0.08, blue: 0.07, alpha: 1.0)
            : UIColor(red: 0.97, green: 0.99, blue: 0.96, alpha: 1.0)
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

    static func navigationAppearance(
        backgroundColor: UIColor = background,
        foregroundColor: UIColor = darkGreen
    ) -> UINavigationBarAppearance {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = backgroundColor
        appearance.shadowColor = .clear
        appearance.titleTextAttributes = [.foregroundColor: foregroundColor]
        appearance.largeTitleTextAttributes = [.foregroundColor: foregroundColor]
        return appearance
    }

    static func applyNavigationAppearance(
        to navigationController: UINavigationController?,
        backgroundColor: UIColor = background,
        foregroundColor: UIColor = darkGreen
    ) {
        let appearance = navigationAppearance(
            backgroundColor: backgroundColor,
            foregroundColor: foregroundColor
        )
        navigationController?.navigationBar.standardAppearance = appearance
        navigationController?.navigationBar.scrollEdgeAppearance = appearance
        navigationController?.navigationBar.compactAppearance = appearance
        navigationController?.navigationBar.tintColor = foregroundColor
        navigationController?.navigationBar.barStyle = foregroundColor.isEqual(UIColor.white) ? .black : .default
        
        // Direct fallbacks to ensure background color is applied
        navigationController?.navigationBar.backgroundColor = backgroundColor
        navigationController?.navigationBar.barTintColor = backgroundColor

        // Set solid background image as the ultimate fallback
        let rect = CGRect(x: 0, y: 0, width: 1, height: 1)
        UIGraphicsBeginImageContext(rect.size)
        if let context = UIGraphicsGetCurrentContext() {
            context.setFillColor(backgroundColor.cgColor)
            context.fill(rect)
            let image = UIGraphicsGetImageFromCurrentImageContext()
            navigationController?.navigationBar.setBackgroundImage(image, for: .default)
        }
        UIGraphicsEndImageContext()
        navigationController?.navigationBar.shadowImage = UIImage()
    }

    static func applyGlobalAppearance() {
        let navAppearance = navigationAppearance()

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
