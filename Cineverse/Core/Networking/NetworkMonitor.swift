//
//  NetworkMonitor.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import Foundation
import Network
import Observation

/// Monitors network reachability changes via `NWPathMonitor`.
@Observable
final class NetworkMonitor {

    // MARK: - Properties
    private(set) var isConnected: Bool = true

    @ObservationIgnored
    private let monitor = NWPathMonitor()

    @ObservationIgnored
    private let queue = DispatchQueue(label: "com.cineverse.networkmonitor")

    // MARK: - Initialization
    init() {
        start()
    }

    deinit {
        monitor.cancel()
    }

    // MARK: - Private Methods
    private func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            let isSatisfied = path.status == .satisfied
            Task { @MainActor [weak self] in
                self?.isConnected = isSatisfied
            }
        }
        monitor.start(queue: queue)
    }
}
