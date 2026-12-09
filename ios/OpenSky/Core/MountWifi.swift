import Foundation
import NetworkExtension

/// Une el iPhone a la Wi-Fi de la montura («SynScan_…») desde la app, con NEHotspotConfiguration.
/// iOS pide confirmación la primera vez; después la red queda guardada como cualquier otra.
enum MountWifi {
    enum Outcome {
        /// Se acaba de unir: iOS tarda unos segundos en tener dirección en esa red.
        case joined
        /// El iPhone ya estaba en esa red.
        case alreadyJoined
    }

    static func join(prefix: String, passphrase: String) async throws -> Outcome {
        let config = passphrase.isEmpty
            ? NEHotspotConfiguration(ssidPrefix: prefix)
            : NEHotspotConfiguration(ssidPrefix: prefix, passphrase: passphrase, isWEP: false)
        // Sin joinOnce: la red debe seguir unida con la pantalla bloqueada durante la sesión.
        config.joinOnce = false
        do {
            try await NEHotspotConfigurationManager.shared.apply(config)
            return .joined
        } catch let error as NSError
            where error.domain == NEHotspotConfigurationErrorDomain
            && error.code == NEHotspotConfigurationError.alreadyAssociated.rawValue {
            return .alreadyJoined
        }
    }

    static func isUserCancel(_ error: Error) -> Bool {
        let e = error as NSError
        return e.domain == NEHotspotConfigurationErrorDomain && e.code == NEHotspotConfigurationError.userDenied.rawValue
    }

    static func message(for error: Error, prefix: String) -> String {
        if isUserCancel(error) { return "Cancelaste la unión a la Wi-Fi «\(prefix)…»." }
        return "No se pudo unir a la Wi-Fi «\(prefix)…» (\(error.localizedDescription)). " +
            "Enciende la montura o únete en Configuración › Wi-Fi."
    }
}
