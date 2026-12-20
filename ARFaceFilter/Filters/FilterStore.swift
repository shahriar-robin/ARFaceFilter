//
//  FilterStore.swift
//  ARFaceFilter
//

import Foundation

nonisolated enum FilterStoreError: Error, Equatable {
    /// `FaceFilterAssets` isn't in the bundle. It must be copied as a folder, not flattened.
    case assetsFolderMissing
    case catalogMissing(URL)
}

/// Loads `filters.json` from the `FaceFilterAssets` folder and resolves its relative texture paths.
nonisolated struct FilterStore: Sendable {
    static let folderName = "FaceFilterAssets"
    static let catalogFileName = "filters.json"

    /// The `FaceFilterAssets` folder. Texture paths in the JSON are relative to it.
    let baseURL: URL
    let catalog: FilterCatalog

    var filters: [FaceFilter] { catalog.filters }

    init(bundle: Bundle = .main) throws {
        guard let baseURL = bundle.url(forResource: Self.folderName, withExtension: nil) else {
            throw FilterStoreError.assetsFolderMissing
        }
        try self.init(baseURL: baseURL)
    }

    init(baseURL: URL) throws {
        let catalogURL = baseURL.appending(path: Self.catalogFileName)
        guard FileManager.default.fileExists(atPath: catalogURL.path(percentEncoded: false)) else {
            throw FilterStoreError.catalogMissing(catalogURL)
        }
        let data = try Data(contentsOf: catalogURL)
        self.baseURL = baseURL
        self.catalog = try JSONDecoder().decode(FilterCatalog.self, from: data)
    }

    func filter(id: FaceFilter.ID) -> FaceFilter? {
        filters.first { $0.id == id }
    }

    /// The file URL for a path in `filters.json`, such as `masks/tiger_mask.png`.
    func url(for relativePath: String) -> URL {
        baseURL.appending(path: relativePath)
    }
}
