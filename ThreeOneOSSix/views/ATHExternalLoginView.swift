import SwiftUI

struct ATHExternalLoginView: View {
    @ObservedObject var manager: LicenseManager
    @State private var key = ""
    @FocusState private var keyFocused: Bool

    private var canSubmit: Bool {
        !key.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !manager.isBusy
    }

    var body: some View {
        ZStack {
            ATHTheme.midnight.ignoresSafeArea()
            LinearGradient(
                colors: [ATHTheme.deepGreen.opacity(0.84), .clear, Color.black.opacity(0.88)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    Spacer(minLength: 36)

                    Image("ATHExternalLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 104, height: 104)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 28, style: .continuous)
                                .stroke(ATHTheme.lightGreen.opacity(0.76), lineWidth: 1.2)
                        }
                        .shadow(color: ATHTheme.green.opacity(0.28), radius: 20, y: 8)

                    Text("ATH IOS")
                        .font(.system(size: 30, weight: .black, design: .rounded))
                        .tracking(2.5)
                        .foregroundStyle(ATHTheme.lightGreen)
                        .padding(.top, 16)

                    Text("PREMIUM ACCESS")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(2.4)
                        .foregroundStyle(ATHTheme.muted)
                        .padding(.top, 7)

                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 12) {
                            Image(systemName: manager.isBusy ? "arrow.triangle.2.circlepath" : "lock.shield.fill")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(ATHTheme.green)
                                .frame(width: 42, height: 42)
                                .background(ATHTheme.green.opacity(0.13), in: Circle())

                            VStack(alignment: .leading, spacing: 4) {
                                Text("SECURE ACCESS")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .tracking(1.0)
                                    .foregroundStyle(.white)
                                Text(manager.isBusy ? "Verifying your access key" : "Enter your license key to continue")
                                    .font(.system(size: 11, weight: .medium, design: .rounded))
                                    .foregroundStyle(ATHTheme.muted)
                            }
                            Spacer()
                            Circle()
                                .fill(manager.isBusy ? ATHTheme.green : ATHTheme.lightGreen)
                                .frame(width: 8, height: 8)
                        }
                        .padding(.bottom, 24)

                        Text("LICENSE KEY")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .tracking(1.7)
                            .foregroundStyle(ATHTheme.lightGreen)
                            .padding(.bottom, 8)

                        HStack(spacing: 12) {
                            Image(systemName: "key.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(ATHTheme.green)
                            TextField("Paste your access key", text: $key)
                                .focused($keyFocused)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                                .onSubmit { activate() }
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.white)
                                .tint(ATHTheme.green)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 54)
                        .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 15, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .stroke(keyFocused ? ATHTheme.green : ATHTheme.green.opacity(0.32), lineWidth: 1)
                        }

                        HStack {
                            Image(systemName: manager.rememberKey ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(ATHTheme.green)
                            Text("Remember this device")
                                .font(.system(size: 11, weight: .medium, design: .rounded))
                                .foregroundStyle(ATHTheme.muted)
                            Spacer()
                            Toggle("", isOn: $manager.rememberKey)
                                .labelsHidden()
                                .tint(ATHTheme.green)
                                .scaleEffect(0.82)
                        }
                        .padding(.top, 14)

                        Button(action: activate) {
                            HStack(spacing: 10) {
                                Image(systemName: manager.isBusy ? "arrow.triangle.2.circlepath" : "arrow.right.circle.fill")
                                Text(manager.isBusy ? "VERIFYING..." : "CONTINUE")
                                    .tracking(1.2)
                            }
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                            .foregroundStyle(ATHTheme.deepGreen)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(
                                LinearGradient(
                                    colors: [ATHTheme.lightGreen, ATHTheme.green],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                in: Capsule()
                            )
                            .overlay(Capsule().stroke(Color.white.opacity(0.45), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .disabled(!canSubmit)
                        .opacity(canSubmit ? 1 : 0.42)
                        .padding(.top, 20)

                        if let message = manager.message {
                            HStack(alignment: .top, spacing: 8) {
                                Image(systemName: "info.circle.fill")
                                Text(message)
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .foregroundStyle(ATHTheme.lightGreen)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(ATHTheme.green.opacity(0.10), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(ATHTheme.green.opacity(0.24), lineWidth: 1))
                            .padding(.top, 14)
                        }
                    }
                    .padding(22)
                    .background(ATHTheme.card.opacity(0.94), in: RoundedRectangle(cornerRadius: 26, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(ATHTheme.green.opacity(0.28), lineWidth: 1))
                    .shadow(color: ATHTheme.green.opacity(0.12), radius: 24, y: 12)
                    .padding(.horizontal, 22)
                    .padding(.top, 32)

                    Text("ATH IOS  •  SECURE LICENSE SYSTEM")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(ATHTheme.muted.opacity(0.72))
                        .padding(.top, 22)

                    Spacer(minLength: 36)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 22)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .preferredColorScheme(.dark)
    }

    private func activate() {
        keyFocused = false
        manager.activate(key: key)
    }
}
