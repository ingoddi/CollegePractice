import Foundation
import SwiftData

@MainActor
final class AuthService {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: - Public

    func register(email: String, phone: String, name: String, password: String) throws -> User {
        let emailTrim = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let phoneNorm = Validation.normalizePhone(phone)

        guard Validation.isValidEmail(emailTrim) else { throw AuthError.invalidInput("Некорректный email.") }
        guard Validation.isValidPhone(phoneNorm) else { throw AuthError.invalidInput("Некорректный телефон.") }
        guard Validation.nonEmpty(name) else { throw AuthError.invalidInput("Имя не должно быть пустым.") }
        guard Validation.isValidPassword(password) else { throw AuthError.invalidInput("Пароль должен быть минимум 8 символов.") }

        if try existsUser(email: emailTrim, phone: phoneNorm) {
            throw AuthError.userAlreadyExists
        }

        let salt = PasswordHasher.makeSalt()
        let hashed = PasswordHasher.hash(password: password, salt: salt)
        let stored = "\(salt):\(hashed)"

        let userRole = try ensureRole(code: "user", title: "Пользователь", rank: 10)

        let user = User(
            email: emailTrim,
            phone: phoneNorm,
            name: name,
            passwordHash: stored,
            role: userRole
        )
        context.insert(user)

        let cart = Cart(owner: user)
        context.insert(cart)
        user.cart = cart

        try context.save()
        return user
    }

    func login(identifier: String, password: String, requestedRoleCode: String) throws -> LoginResult {
        let idTrim = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Validation.nonEmpty(idTrim) else { throw AuthError.invalidInput("Введите email или телефон.") }
        guard Validation.nonEmpty(password) else { throw AuthError.invalidInput("Введите пароль.") }

        let emailCandidate = idTrim.lowercased()
        let phoneCandidate = Validation.normalizePhone(idTrim)

        guard let user = try findUser(email: emailCandidate, phone: phoneCandidate) else {
            throw AuthError.wrongCredentials
        }
        let parts = user.passwordHash.split(separator: ":", maxSplits: 1).map(String.init)
        guard parts.count == 2 else { throw AuthError.wrongCredentials }

        let salt = parts[0]
        let expectedHash = parts[1]
        let actualHash = PasswordHasher.hash(password: password, salt: salt)
        guard actualHash == expectedHash else { throw AuthError.wrongCredentials }

        if user.cart == nil {
            let cart = Cart(owner: user)
            context.insert(cart)
            user.cart = cart
            try context.save()
        }

        let effectiveRole = try resolveEffectiveRole(for: user, requestedRoleCode: requestedRoleCode)

        return LoginResult(user: user, effectiveRole: effectiveRole)
    }

    /// Для UI: список ролей, под которыми можно войти (<= роли пользователя в БД)
    func allowedLoginRolesOptions(for identifier: String) throws -> [RoleOption] {
        let idTrim = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard Validation.nonEmpty(idTrim) else {
            return [RoleOption(code: "user", title: "Пользователь", rank: 10)]
        }

        let emailCandidate = idTrim.lowercased()
        let phoneCandidate = Validation.normalizePhone(idTrim)

        guard let user = try findUser(email: emailCandidate, phone: phoneCandidate),
              let maxRank = user.role?.rank
        else {
            return [RoleOption(code: "user", title: "Пользователь", rank: 10)]
        }

        _ = try ensureRole(code: "user", title: "Пользователь", rank: 10)
        _ = try ensureRole(code: "manager", title: "Менеджер", rank: 20)
        _ = try ensureRole(code: "admin", title: "Администратор", rank: 30)

        let roles = try context.fetch(FetchDescriptor<RoleEntity>(sortBy: [SortDescriptor(\.rank)]))
        let allowed = roles
            .filter { $0.rank <= maxRank }
            .map { RoleOption(code: $0.code, title: $0.title, rank: $0.rank) }

        return allowed.isEmpty ? [RoleOption(code: "user", title: "Пользователь", rank: 10)] : allowed
    }

    // MARK: - Helpers

    private func existsUser(email: String, phone: String) throws -> Bool {
        try findUser(email: email, phone: phone) != nil
    }

    private func findUser(email: String, phone: String) throws -> User? {
        let predicate = #Predicate<User> { $0.email == email || $0.phone == phone }
        var desc = FetchDescriptor(predicate: predicate)
        desc.fetchLimit = 1
        return try context.fetch(desc).first
    }

    private func ensureRole(code: String, title: String, rank: Int) throws -> RoleEntity {
        let predicate = #Predicate<RoleEntity> { $0.code == code }
        var desc = FetchDescriptor(predicate: predicate)
        desc.fetchLimit = 1

        if let existing = try context.fetch(desc).first {
            if existing.rank != rank { existing.rank = rank }
            if existing.title != title { existing.title = title }
            return existing
        }

        let role = RoleEntity(code: code, title: title, rank: rank)
        context.insert(role)
        return role
    }

    private func resolveEffectiveRole(for user: User, requestedRoleCode: String) throws -> RoleEntity {
        let defaultUserRole = try ensureRole(code: "user", title: "Пользователь", rank: 10)

        let maxRole = user.role ?? defaultUserRole
        let maxRank = maxRole.rank

        let requested = (try roleByCode(requestedRoleCode)) ?? defaultUserRole

        if requested.rank > maxRank {
            return maxRole
        }
        return requested
    }

    private func roleByCode(_ code: String) throws -> RoleEntity? {
        let predicate = #Predicate<RoleEntity> { $0.code == code }
        var desc = FetchDescriptor(predicate: predicate)
        desc.fetchLimit = 1
        return try context.fetch(desc).first
    }
}
