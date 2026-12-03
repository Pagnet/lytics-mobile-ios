//
//  AnalyticsEventProviders.swift
//  Analytics
//
//  Created by Victor C Tavernari on 07/05/20.
//  Copyright © 2020 Taverna Apps. All rights reserved.
//

import Foundation

public protocol ProvidersContainer {
    static var providers: [ProviderType] { get }
    static func register(provider: ProviderType) throws
    static func unregister(provider: ProviderType) 
    static func unregisterAllProviders()
    /// Decide, antes de qualquer provider, se um erro deve ser despachado. Devolver `false` descarta o erro em todos
    /// os providers de uma vez. Use só para fluxo esperado que o app já trata e que não tem nada a corrigir.
    static var shouldDispatchError: ((Error, [String: Any?]?) -> Bool)? { get }
}

public extension ProvidersContainer {
    static var shouldDispatchError: ((Error, [String: Any?]?) -> Bool)? { nil }
}
