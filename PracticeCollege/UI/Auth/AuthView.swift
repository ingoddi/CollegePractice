import SwiftUI
import SwiftData

enum AuthMode: String, CaseIterable {
    case login = "Вход"
    case register = "Регистрация"
}

struct AuthView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var session: SessionStore

    @State private var mode: AuthMode = .login

    // Login
    @State private var identifier: String = ""
    @State private var loginPassword: String = ""

    // Register
    @State private var regEmail: String = ""
    @State private var regPhone: String = ""
    @State private var regName: String = ""
    @State private var regPassword: String = ""

    // Role override
    @State private var loginAsRoleCode: String = "user"
    @State private var availableLoginRoleOptions: [RoleOption] = [
        RoleOption(code: "user", title: "Пользователь", rank: 10),
        RoleOption(code: "manager", title: "Менеджер", rank: 50),
        RoleOption(code: "admin", title: "Администратор", rank: 100)
    ]

    // Alert
    @State private var errorText: String?
    @State private var showErrorAlert = false

    var body: some View {
        ZStack {
            Color.app(.background).ignoresSafeArea()

            VStack(spacing: 16) {
                header

                Picker("", selection: $mode) {
                    ForEach(AuthMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .tint(Color.app(.accent))
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.app(.surface2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                )

                VStack(spacing: 12) {
                    if mode == .login {
                        inputField(title: "Email или телефон", text: $identifier)
                            .onChange(of: identifier) { _, _ in
                                Task { await updateAvailableRolesForLogin() }
                            }

                        secureField(title: "Пароль", text: $loginPassword)

                        if availableLoginRoleOptions.count > 1 {
                            rolePickerIfNeeded
                        }

                        actionButton(title: "Войти") { handleLogin() }
                    } else {
                        inputField(title: "Имя", text: $regName)
                        inputField(title: "Email", text: $regEmail)
                        inputField(title: "Телефон", text: $regPhone)
                        secureField(title: "Пароль (мин. 8 символов)", text: $regPassword)

                        Text("Роль при регистрации: Пользователь")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(Color.app(.textSecondary))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.top, 4)

                        actionButton(title: "Создать аккаунт") { handleRegister() }
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.app(.surface))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                )

                Spacer(minLength: 0)
            }
            .padding(20)
            .frame(maxWidth: 520)
        }
        .task {
            await updateAvailableRolesForLogin()
        }
        .alert("Ошибка", isPresented: $showErrorAlert) {
            Button("Ок", role: .cancel) {}
        } message: {
            Text(errorText ?? "Неизвестная ошибка.")
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            Text("InfoSystem")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.app(.textPrimary))
        }
        .padding(.bottom, 6)
    }

    // MARK: - Role picker

    private var rolePickerIfNeeded: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Войти как")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.app(.textSecondary))

            Picker("", selection: $loginAsRoleCode) {
                ForEach(availableLoginRoleOptions) { opt in
                    Text(opt.title).tag(opt.code)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.app(.surface2))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.app(.border), lineWidth: 1)
                    )
            )

            if let hint = roleHintText {
                Text(hint)
                    .font(.footnote)
                    .foregroundStyle(Color.app(.textSecondary))
            }
        }
        .padding(.top, 4)
    }

    private var roleHintText: String? {
        guard availableLoginRoleOptions.count > 1 else { return nil }
        let max = availableLoginRoleOptions.max(by: { $0.rank < $1.rank })
        guard let max else { return nil }
        return "Вы можете войти как \(max.title) или ниже."
    }

    // MARK: - UI helpers

    private func inputField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.app(.textSecondary))

            TextField("", text: text)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled(true)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.app(.surface2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                )
                .foregroundStyle(Color.app(.textPrimary))
        }
    }

    private func secureField(title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.app(.textSecondary))

            SecureField("", text: text)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.app(.surface2))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.app(.border), lineWidth: 1)
                        )
                )
                .foregroundStyle(Color.app(.textPrimary))
        }
    }

    private func actionButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Spacer()
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.app(.textPrimary))
                Spacer()
            }
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: [Color.app(.accent), Color.app(.accent2)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .padding(.top, 6)
    }

    // MARK: - Role calculation

    @MainActor
    private func updateAvailableRolesForLogin() async {
        let idTrim = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !idTrim.isEmpty else {
            availableLoginRoleOptions = [
                RoleOption(code: "user", title: "Пользователь", rank: 10),
                RoleOption(code: "manager", title: "Менеджер", rank: 50),
                RoleOption(code: "admin", title: "Администратор", rank: 100)
            ]
            loginAsRoleCode = "user"
            return
        }

        let auth = AuthService(context: modelContext)

        do {
            let opts = try auth.allowedLoginRolesOptions(for: idTrim)
            availableLoginRoleOptions = opts

            if !opts.contains(where: { $0.code == loginAsRoleCode }) {
                loginAsRoleCode = opts.first?.code ?? "user"
            }
        } catch {
            availableLoginRoleOptions = [
                RoleOption(code: "user", title: "Пользователь", rank: 10),
                RoleOption(code: "manager", title: "Менеджер", rank: 50),
                RoleOption(code: "admin", title: "Администратор", rank: 100)
            ]
            loginAsRoleCode = "user"
        }
    }

    // MARK: - Actions

    @MainActor
    private func handleRegister() {
        clearError()
        let auth = AuthService(context: modelContext)

        do {
            let user = try auth.register(
                email: regEmail,
                phone: regPhone,
                name: regName,
                password: regPassword
            )
            session.signIn(user: user, asRoleCode: "user")
        } catch {
            showError(error)
        }
    }

    @MainActor
    private func handleLogin() {
        clearError()
        let auth = AuthService(context: modelContext)

        do {
            let idTrim = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
            let allowedOptions: [RoleOption]
            if idTrim.isEmpty {
                allowedOptions = [
                    RoleOption(code: "user", title: "Пользователь", rank: 10),
                    RoleOption(code: "manager", title: "Менеджер", rank: 50),
                    RoleOption(code: "admin", title: "Администратор", rank: 100)
                ]
            } else {
                allowedOptions = try auth.allowedLoginRolesOptions(for: idTrim)
            }

            guard let selected = (allowedOptions.first { $0.code == loginAsRoleCode }) ?? availableLoginRoleOptions.first(where: { $0.code == loginAsRoleCode }) else {
                throw NSError(domain: "Auth", code: 0, userInfo: [NSLocalizedDescriptionKey: "Выбранная роль недоступна."])
            }
            let maxAllowed = allowedOptions.max(by: { $0.rank < $1.rank })

            if let maxAllowed, selected.rank > maxAllowed.rank {
                throw NSError(domain: "Auth", code: 1, userInfo: [NSLocalizedDescriptionKey: "Недостаточно прав для входа как \(selected.title). Выберите доступную роль."])
            }

            let result = try auth.login(
                identifier: identifier,
                password: loginPassword,
                requestedRoleCode: loginAsRoleCode
            )
            session.signIn(user: result.user, asRoleCode: result.effectiveRole.code)
        } catch {
            showError(error)
        }
    }

    // MARK: - Alert helpers

    private func clearError() {
        errorText = nil
        showErrorAlert = false
    }

    private func showError(_ error: Error) {
        errorText = (error as? LocalizedError)?.errorDescription ?? "Неизвестная ошибка."
        showErrorAlert = true
    }
}

