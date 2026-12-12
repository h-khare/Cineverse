//
//  ImageCacheProtocol.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import UIKit

protocol ImageCacheProtocol: Sendable {

    func image(for url: URL) async -> UIImage?
    func imageData(for url: URL) async -> Data?
    func insert(
        _ image: UIImage,
        data: Data,
        for url: URL
    ) async
    func removeImage(for url: URL) async
    func clearMemory() async
    func clearDisk() async
}
