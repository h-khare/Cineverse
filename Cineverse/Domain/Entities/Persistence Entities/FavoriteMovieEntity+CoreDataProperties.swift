//
//  FavoriteMovieEntity+CoreDataProperties.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

public import Foundation
public import CoreData

public typealias FavoriteMovieEntityCoreDataPropertiesSet = NSSet

extension FavoriteMovieEntity {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<FavoriteMovieEntity> {
        return NSFetchRequest<FavoriteMovieEntity>(entityName: "FavoriteMovieEntity")
    }

    @NSManaged nonisolated public var createAt: Date?
    @NSManaged nonisolated public var genre: String?
    @NSManaged nonisolated public var id: UUID?
    @NSManaged nonisolated public var movieId: String?
    @NSManaged nonisolated public var imdbRating: String?
    @NSManaged nonisolated public var localPosterPath: String?
    @NSManaged nonisolated public var plot: String?
    @NSManaged nonisolated public var posterURL: String?
    @NSManaged nonisolated public var released: String?
    @NSManaged nonisolated public var title: String?
    @NSManaged nonisolated public var year: String?

}

extension FavoriteMovieEntity: Identifiable {

}
