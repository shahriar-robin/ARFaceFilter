//
//  ARFaceFilterTests.swift
//  ARFaceFilterTests
//

import Foundation
import Testing
@testable import ARFaceFilter

struct FilterStoreTests {

    @Test func decodesAllFilters() throws {
        let store = try FilterStore(bundle: .main)

        #expect(!store.filters.isEmpty)
        let ids = store.filters.map(\.id)
        #expect(Set(ids).count == ids.count, "Filter ids must be unique: \(ids)")
    }

    @Test func everyTextureFileExists() throws {
        let store = try FilterStore(bundle: .main)

        for filter in store.filters {
            for path in filter.texturePaths {
                let url = store.url(for: path)
                #expect(
                    FileManager.default.fileExists(atPath: url.path(percentEncoded: false)),
                    "Filter '\(filter.id)' references a missing texture: \(path)"
                )
            }
        }
    }

    @Test func optionalKeysUseDefaults() throws {
        let json = """
        {
          "schemaVersion": 1,
          "filters": [{
            "id": "test", "title": "Test", "hint": "",
            "mask": { "texture": "masks/test.png" },
            "parts": [{
              "texture": "parts/test.png", "widthM": 0.1, "heightM": 0.1,
              "positionM": [0, 0, 0]
            }],
            "thumbnail": "thumbnails/test.png"
          }]
        }
        """
        let catalog = try JSONDecoder().decode(FilterCatalog.self, from: Data(json.utf8))
        let filter = try #require(catalog.filters.first)

        #expect(filter.mask.opacity == 1)
        #expect(filter.mask.blendMode == nil)
        #expect(filter.mask.drivers.isEmpty)
        let part = try #require(filter.parts.first)
        #expect(part.pivot == .center)
        #expect(part.rotationDeg == .zero)
        #expect(part.drivers.isEmpty)
        #expect(part.occludedByFace == false)
    }
}
