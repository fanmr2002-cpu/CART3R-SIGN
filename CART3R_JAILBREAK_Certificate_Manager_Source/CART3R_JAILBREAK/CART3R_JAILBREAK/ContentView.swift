import SwiftUI
import UniformTypeIdentifiers
import Security

@main
struct CART3R_JAILBREAKApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showIPAImporter = false
    @State private var showCertificateImporter = false
    @State private var showPasswordSheet = false
    @State private var certificatePassword = ""
    @State private var pendingPKCS12: Data?
    @State private var selectedIPA = "No IPA selected"
    @State private var certificateName = "No certificate imported"
    @State private var certificateExpiry = "Not checked"
    @State private var certificateStatus = "No certificate"
    @State private var certificateMessage = "Import a .p12 or .pfx file to inspect its certificate."
    @State private var showError = false
    @State private var errorMessage = ""

    private let red = Color(red: 1.0, green: 0.12, blue: 0.25)

    var body: some View {
        ZStack {
            Color(red: 0.025, green: 0.025, blue: 0.035).ignoresSafeArea()
            VStack(spacing: 16) {
                header
                TabView(selection: $selectedTab) {
                    dashboard.tag(0)
                    certificateManager.tag(1)
                    ipaManager.tag(2)
                    compatibility.tag(3)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                HStack(spacing: 6) {
                    tabButton("Home", icon: "house.fill", index: 0)
                    tabButton("Certificate", icon: "checkmark.seal", index: 1)
                    tabButton("IPA", icon: "doc.zipper", index: 2)
                    tabButton("Check", icon: "checkmark.shield", index: 3)
                }
            }
            .padding()
        }
        .tint(red)
        .fileImporter(
            isPresented: $showIPAImporter,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                selectedIPA = urls.first?.lastPathComponent ?? "No IPA selected"
            case .failure(let error):
                showErrorMessage(error.localizedDescription)
            }
        }
        .fileImporter(
            isPresented: $showCertificateImporter,
            allowedContentTypes: [.data],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                guard ["p12", "pfx"].contains(url.pathExtension.lowercased()) else {
                    showErrorMessage("Choose a .p12 or .pfx certificate file.")
                    return
                }
                do {
                    let canRead = url.startAccessingSecurityScopedResource()
                    defer { if canRead { url.stopAccessingSecurityScopedResource() } }
                    pendingPKCS12 = try Data(contentsOf: url)
                    certificatePassword = ""
                    showPasswordSheet = true
                } catch {
                    showErrorMessage("Could not read the selected file.")
                }
            case .failure(let error):
                showErrorMessage(error.localizedDescription)
            }
        }
        .sheet(isPresented: $showPasswordSheet) {
            passwordEntry
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .alert("Import failed", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Image(systemName: "terminal.fill")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(red)
            Text("CART3R")
                .font(.system(size: 29, weight: .black, design: .rounded))
                .tracking(4)
                .foregroundStyle(.white)
            Text("JAILBREAK TOOLKIT")
                .font(.caption2.weight(.bold))
                .tracking(3)
                .foregroundStyle(red)
        }
        .padding(.top, 8)
    }

    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("SYSTEM STATUS").font(.caption.bold()).foregroundStyle(.white.opacity(0.7))
                        Spacer()
                        Label("READY", systemImage: "checkmark.circle.fill")
                            .font(.caption.bold()).foregroundStyle(.green)
                    }
                    Text("CART3R is ready")
                        .font(.title3.bold()).foregroundStyle(.white)
                    Text("Import a certificate to inspect its identity and expiry date.")
                        .font(.subheadline).foregroundStyle(.white.opacity(0.65))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(red: 0.12, green: 0.035, blue: 0.055))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(red.opacity(0.7), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 18))

                sectionTitle("DEVICE INFORMATION")
                infoRow("Device", value: deviceModel)
                infoRow("iOS version", value: UIDevice.current.systemVersion)
                infoRow("Certificate", value: certificateStatus)
                Text("Certificate inspection happens on this device. The app does not upload your certificate or save its private key.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
        }
    }

    private var certificateManager: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 13) {
                sectionTitle("CERTIFICATE MANAGER")
                Text("Import a .p12 or .pfx file and enter its password. CART3R reads the certificate details locally.")
                    .font(.subheadline).foregroundStyle(.secondary)

                Button {
                    showCertificateImporter = true
                } label: {
                    Label("Import certificate", systemImage: "doc.badge.plus")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(red)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)

                VStack(alignment: .leading, spacing: 10) {
                    Label(certificateStatus.uppercased(), systemImage: certificateStatus == "Valid date" ? "checkmark.seal.fill" : "info.circle.fill")
                        .font(.headline)
                        .foregroundStyle(certificateStatus == "Valid date" ? .green : .orange)
                    infoRow("Certificate name", value: certificateName)
                    infoRow("Expiration", value: certificateExpiry)
                    Text(certificateMessage)
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .padding()
                .background(Color.white.opacity(0.055))
                .clipShape(RoundedRectangle(cornerRadius: 15))

                Text("Note: an unexpired certificate is not proof that Apple will accept it or that it is not revoked. This screen checks the certificate date only.")
                    .font(.footnote).foregroundStyle(.secondary)
                Text("For safety, CART3R does not retain the private key or sign/install IPA files.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
        }
    }

    private var ipaManager: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("IPA FILE MANAGER")
            Text("Choose an IPA from Files. This version can identify the selected file, but iOS does not let an ordinary app install arbitrary IPA files itself.")
                .font(.subheadline).foregroundStyle(.secondary)
            Button {
                showIPAImporter = true
            } label: {
                Label("Choose IPA", systemImage: "folder")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(red)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            infoRow("Selected file", value: selectedIPA)
            Spacer()
        }
        .padding(.vertical, 8)
    }

    private var compatibility: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                sectionTitle("DEVICE CHECK")
                infoRow("Device", value: deviceModel)
                infoRow("iOS version", value: UIDevice.current.systemVersion)
                infoRow("Jailbreak state", value: "Not detected")
                infoRow("Live exploit check", value: "Not available")
                Text("This page reports basic device information only. It does not run exploits or claim jailbreak compatibility.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
        }
    }

    private var passwordEntry: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Certificate password")
                .font(.title3.bold())
            Text("Enter the password for your .p12/.pfx file. Do not use certificates or passwords belonging to someone else.")
                .font(.footnote).foregroundStyle(.secondary)
            SecureField("Password", text: $certificatePassword)
                .textFieldStyle(.roundedBorder)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            HStack {
                Button("Cancel", role: .cancel) {
                    pendingPKCS12 = nil
                    showPasswordSheet = false
                }
                Spacer()
                Button("Inspect") {
                    inspectCertificate()
                }
                .fontWeight(.bold)
                .disabled(pendingPKCS12 == nil)
            }
            Spacer()
        }
        .padding(22)
        .background(Color(red: 0.04, green: 0.04, blue: 0.05))
    }

    private var deviceModel: String {
        #if targetEnvironment(simulator)
        return "iOS Simulator"
        #else
        return UIDevice.current.model
        #endif
    }

    private func inspectCertificate() {
        guard let data = pendingPKCS12 else { return }
        let options = [kSecImportExportPassphrase as String: certificatePassword]
        var items: CFArray?
        let status = SecPKCS12Import(data as CFData, options as CFDictionary, &items)
        guard status == errSecSuccess,
              let entries = items as? [[String: Any]],
              let identity = entries.first?[kSecImportItemIdentity as String] as? SecIdentity
        else {
            showPasswordSheet = false
            pendingPKCS12 = nil
            certificatePassword = ""
            showErrorMessage("The file or password is incorrect, or the certificate could not be read.")
            return
        }

        var certificate: SecCertificate?
        let identityStatus = SecIdentityCopyCertificate(identity, &certificate)
        guard identityStatus == errSecSuccess, let cert = certificate else {
            showPasswordSheet = false
            pendingPKCS12 = nil
            showErrorMessage("The certificate identity could not be read.")
            return
        }

        let name = SecCertificateCopySubjectSummary(cert) as String? ?? "Unnamed certificate"
        var readError: Unmanaged<CFError>?
        let keys = [kSecOIDX509V1ValidityNotAfter] as CFArray
        let values = SecCertificateCopyValues(cert, keys, &readError) as? [CFString: Any]
        let validity = values?[kSecOIDX509V1ValidityNotAfter] as? [CFString: Any]
        let expiry = validity?[kSecPropertyKeyValue] as? Date

        certificateName = name
        if let expiry {
            certificateExpiry = DateFormatter.localizedString(from: expiry, dateStyle: .medium, timeStyle: .short)
            if expiry > Date() {
                certificateStatus = "Valid date"
                certificateMessage = "The certificate has not reached its listed expiration date. Revocation and Apple trust status are not checked."
            } else {
                certificateStatus = "Expired"
                certificateMessage = "The listed certificate expiration date has passed."
            }
        } else {
            certificateExpiry = "Could not read"
            certificateStatus = "Imported"
            certificateMessage = "Certificate identity imported, but its expiration date could not be read."
        }

        // Do not persist the imported identity or its private key.
        pendingPKCS12 = nil
        certificatePassword = ""
        showPasswordSheet = false
    }

    private func showErrorMessage(_ message: String) {
        errorMessage = message
        showError = true
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.caption.bold()).tracking(2).foregroundStyle(red)
    }

    private func infoRow(_ title: String, value: String) -> some View {
        HStack(alignment: .top) {
            Text(title).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold).multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .padding(13)
        .background(Color.white.opacity(0.055))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func tabButton(_ title: String, icon: String, index: Int) -> some View {
        Button { selectedTab = index } label: {
            VStack(spacing: 5) {
                Image(systemName: icon)
                Text(title).font(.caption2)
            }
            .foregroundStyle(selectedTab == index ? red : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 9)
            .background(selectedTab == index ? red.opacity(0.12) : .clear)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}
