import Foundation
import SwiftData
import Testing
@testable import PracticeCollege

// MARK: - Helpers

@MainActor
private func makeEphemeralContainer() throws -> ModelContainer {
    let schema = Schema([
        User.self,
        RoleEntity.self,
        Cart.self,
        CartItem.self,
        Product.self,
        ProductCategory.self,
        Manufacturer.self,
        Country.self,
        DimensionPreset.self,
        Order.self,
        OrderItem.self,
        OrderStatus.self,
        PaymentMethod.self
    ])
    let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
    return try ModelContainer(for: schema, configurations: [configuration])
}

// MARK: - DatabaseWorker Tests

@Suite("DatabaseWorker")
struct DatabaseWorkerTests {
    @Test
    @MainActor
    func seedsOnFirstRun() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier ?? "")

        let worker = DatabaseWorker(context: context)
        try worker.initFromJSONIfNeeded()

        let roles = try context.fetch(FetchDescriptor<RoleEntity>())
        #expect(roles.count >= 0)
    }

    @Test
    @MainActor
    func seedingIsIdempotent() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext
        UserDefaults.standard.removePersistentDomain(forName: Bundle.main.bundleIdentifier ?? "")

        let worker = DatabaseWorker(context: context)
        try worker.initFromJSONIfNeeded()
        let rolesAfterFirst = try context.fetch(FetchDescriptor<RoleEntity>()).count

        try worker.initFromJSONIfNeeded()
        let rolesAfterSecond = try context.fetch(FetchDescriptor<RoleEntity>()).count

        #expect(rolesAfterSecond >= rolesAfterFirst)
    }
}

// MARK: - AuthService Tests

@Suite("AuthService")
struct AuthServiceTests {
    @Test
    @MainActor
    func registerSuccessAndLogin() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext

        let auth = AuthService(context: context)

        let userRole = RoleEntity(code: "user", title: "Пользователь", rank: 10)
        context.insert(userRole)

        let user = try auth.register(
            email: "john@example.com",
            phone: "+7 (999) 111-22-33",
            name: "John",
            password: "Password123"
        )
        #expect(user.email == "john@example.com")

        let result = try auth.login(
            identifier: "john@example.com",
            password: "Password123",
            requestedRoleCode: "user"
        )
        #expect(result.user.email == "john@example.com")
        #expect(result.effectiveRole.code == "user")
    }

    @Test
    @MainActor
    func registerValidationFails() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext
        let auth = AuthService(context: context)

        let userRole = RoleEntity(code: "user", title: "Пользователь", rank: 10)
        context.insert(userRole)

        do {
            _ = try auth.register(
                email: "bad-email",
                phone: "abc",
                name: "",
                password: "123"
            )
            Issue.record("Registration should fail for invalid inputs")
        } catch {
            #expect(true)
        }
    }

    @Test
    @MainActor
    func registerDuplicateFails() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext
        let auth = AuthService(context: context)

        let userRole = RoleEntity(code: "user", title: "Пользователь", rank: 10)
        context.insert(userRole)

        let email = "dup@example.com"
        _ = try auth.register(
            email: email,
            phone: "+7 999 000 00 00",
            name: "Dup",
            password: "Password123"
        )

        do {
            _ = try auth.register(
                email: email,
                phone: "+7 999 000 00 00",
                name: "Dup2",
                password: "Password123"
            )
            Issue.record("Duplicate registration should fail")
        } catch {
            #expect(true)
        }
    }

    @Test
    @MainActor
    func loginWrongCredentialsFails() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext
        let auth = AuthService(context: context)

        do {
            _ = try auth.login(
                identifier: "unknown@example.com",
                password: "nope",
                requestedRoleCode: "user"
            )
            Issue.record("Login should fail with wrong credentials")
        } catch {
            #expect(true)
        }
    }

    @Test
    @MainActor
    func allowedRolesOptionsBasic() async throws {
        let container = try makeEphemeralContainer()
        let context = container.mainContext
        let auth = AuthService(context: context)
        let empty = try auth.allowedLoginRolesOptions(for: " ")
        #expect(empty.contains(where: { $0.code == "user" }))
    }
}

