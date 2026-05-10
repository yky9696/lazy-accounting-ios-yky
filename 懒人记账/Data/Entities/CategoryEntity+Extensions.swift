import Foundation
import CoreData

@objc(CategoryEntity)
public class CategoryEntity: NSManagedObject, Identifiable {}

extension CategoryEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CategoryEntity> {
        return NSFetchRequest<CategoryEntity>(entityName: "CategoryEntity")
    }

    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var emoji: String
    @NSManaged public var colorHex: String
    @NSManaged public var isIncome: Bool
    @NSManaged public var isDefault: Bool
    @NSManaged public var sortOrder: Int16
    @NSManaged public var createdAt: Date
}
