import Foundation
import WidgetKit

/// Shared cache between the main app and the widget extension.
/// The main app writes to the App Group UserDefaults; the widget reads from it.
struct WidgetCache {
    static let appGroupID = "group.com.propertyengine.app"
    static let topPropertiesKey = "cached_top_properties"
    static let totalCountKey = "total_property_count"

    /// Call this from the main app whenever the property list is refreshed.
    static func updateCache(properties: [CachedProperty], total: Int) {
        guard let defaults = UserDefaults(suiteName: appGroupID) else { return }
        if let encoded = try? JSONEncoder().encode(properties) {
            defaults.set(encoded, forKey: topPropertiesKey)
        }
        defaults.set(total, forKey: totalCountKey)
        // Reload all widget timelines so they pick up the latest data
        WidgetCenter.shared.reloadAllTimelines()
    }
}
