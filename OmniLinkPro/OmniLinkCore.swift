import Foundation
import CoreGraphics
import SwiftUI
import UIKit
import AVFoundation
import Network
import PhotosUI
import Vision
import CoreImage
import CoreMotion

// MARK: - Models

struct SavedHost: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var name: String
    var endpoint: String
    var pin: String
    var macAddress: String
    var lastConnected: Date = Date()

    var isCloud: Bool {
        endpoint.lowercased().contains("https://") || endpoint.lowercased().contains("trycloudflare")
    }
}

struct MonitorItem: Identifiable, Codable, Hashable {
    var id: String
    var name: String
}

struct WindowItem: Identifiable, Codable, Hashable {
    var Hwnd: Int64
    var Title: String
    var ProcessName: String
    var Width: Int
    var Height: Int
    var IsEmulator: Bool

    var id: Int64 { Hwnd }
}

struct MacroItem: Identifiable, Codable, Hashable {
    var Id: String
    var Name: String
    var LoopCount: Int
    var StepCount: Int

    var id: String { Id }
}

struct RemoteProcessItem: Identifiable, Codable, Hashable {
    var Pid: Int
    var Name: String
    var Title: String
    var RamMb: Double

    var id: Int { Pid }
}

struct SharedFileItem: Identifiable, Codable, Hashable {
    var name: String
    var sizeKb: Int
    var isApk: Bool

    var id: String { name }
}

struct SharedFilesResponse: Codable {
    var ok: Bool
    var files: [SharedFileItem]?
}

struct GenericApiResponse: Codable {
    var ok: Bool?
    var message: String?
    var error: String?
}

struct TelemetryState {
    var cpu: Int = 0
    var ram: Int = 0
    var fps: Int = 0
    var pingMs: Int = 0
    var mbps: Double = 0.0
    var privacyOn: Bool = false
    var keepAwakeOn: Bool = false
    var audioOn: Bool = false
    var macroRunning: Bool = false
    var macroRecording: Bool = false
    var autoClickOn: Bool = false
    var syncCount: Int = 0
}

struct GamepadButtonModel: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var label: String
    var vk: Int
    var xPct: CGFloat
    var yPct: CGFloat

    static let defaultLayout: [GamepadButtonModel] = [
        GamepadButtonModel(label: "W", vk: 87, xPct: 0.13, yPct: 0.56),
        GamepadButtonModel(label: "A", vk: 65, xPct: 0.05, yPct: 0.70),
        GamepadButtonModel(label: "S", vk: 83, xPct: 0.13, yPct: 0.84),
        GamepadButtonModel(label: "D", vk: 68, xPct: 0.21, yPct: 0.70),
        GamepadButtonModel(label: "SHIFT", vk: 16, xPct: 0.05, yPct: 0.40),
        GamepadButtonModel(label: "ESC", vk: 27, xPct: 0.05, yPct: 0.14),
        GamepadButtonModel(label: "SPACE", vk: 32, xPct: 0.77, yPct: 0.82),
        GamepadButtonModel(label: "E", vk: 69, xPct: 0.86, yPct: 0.65),
        GamepadButtonModel(label: "R", vk: 82, xPct: 0.76, yPct: 0.63),
        GamepadButtonModel(label: "Q", vk: 81, xPct: 0.67, yPct: 0.76),
        GamepadButtonModel(label: "F", vk: 70, xPct: 0.88, yPct: 0.47)
    ]

    static let fpsPreset: [GamepadButtonModel] = [
        GamepadButtonModel(label: "W", vk: 87, xPct: 0.13, yPct: 0.56),
        GamepadButtonModel(label: "A", vk: 65, xPct: 0.05, yPct: 0.70),
        GamepadButtonModel(label: "S", vk: 83, xPct: 0.13, yPct: 0.84),
        GamepadButtonModel(label: "D", vk: 68, xPct: 0.21, yPct: 0.70),
        GamepadButtonModel(label: "SPRINT", vk: 16, xPct: 0.05, yPct: 0.42),
        GamepadButtonModel(label: "CROUCH", vk: 17, xPct: 0.22, yPct: 0.84),
        GamepadButtonModel(label: "TAB", vk: 9, xPct: 0.14, yPct: 0.15),
        GamepadButtonModel(label: "ESC", vk: 27, xPct: 0.05, yPct: 0.15),
        GamepadButtonModel(label: "JUMP", vk: 32, xPct: 0.88, yPct: 0.80),
        GamepadButtonModel(label: "RELOAD", vk: 82, xPct: 0.77, yPct: 0.62),
        GamepadButtonModel(label: "USE E", vk: 69, xPct: 0.88, yPct: 0.62),
        GamepadButtonModel(label: "1", vk: 49, xPct: 0.68, yPct: 0.80),
        GamepadButtonModel(label: "2", vk: 50, xPct: 0.78, yPct: 0.80)
    ]

    static let mobaPreset: [GamepadButtonModel] = [
        GamepadButtonModel(label: "Q", vk: 81, xPct: 0.66, yPct: 0.82),
        GamepadButtonModel(label: "W", vk: 87, xPct: 0.73, yPct: 0.68),
        GamepadButtonModel(label: "E", vk: 69, xPct: 0.82, yPct: 0.58),
        GamepadButtonModel(label: "R", vk: 82, xPct: 0.91, yPct: 0.52),
        GamepadButtonModel(label: "D", vk: 68, xPct: 0.78, yPct: 0.84),
        GamepadButtonModel(label: "F", vk: 70, xPct: 0.89, yPct: 0.82),
        GamepadButtonModel(label: "1", vk: 49, xPct: 0.06, yPct: 0.55),
        GamepadButtonModel(label: "2", vk: 50, xPct: 0.15, yPct: 0.55),
        GamepadButtonModel(label: "3", vk: 51, xPct: 0.06, yPct: 0.72),
        GamepadButtonModel(label: "B VỀ", vk: 66, xPct: 0.15, yPct: 0.72),
        GamepadButtonModel(label: "SPACE", vk: 32, xPct: 0.10, yPct: 0.86),
        GamepadButtonModel(label: "TAB", vk: 9, xPct: 0.06, yPct: 0.16)
    ]

    static let emulatorMmoPreset: [GamepadButtonModel] = [
        GamepadButtonModel(label: "AUTO", vk: 65, xPct: 0.07, yPct: 0.48),
        GamepadButtonModel(label: "TÚI B", vk: 66, xPct: 0.07, yPct: 0.64),
        GamepadButtonModel(label: "MAP M", vk: 77, xPct: 0.07, yPct: 0.80),
        GamepadButtonModel(label: "SK 1", vk: 49, xPct: 0.70, yPct: 0.82),
        GamepadButtonModel(label: "SK 2", vk: 50, xPct: 0.77, yPct: 0.67),
        GamepadButtonModel(label: "SK 3", vk: 51, xPct: 0.87, yPct: 0.60),
        GamepadButtonModel(label: "ULTI", vk: 52, xPct: 0.88, yPct: 0.80),
        GamepadButtonModel(label: "SPACE", vk: 32, xPct: 0.58, yPct: 0.84),
        GamepadButtonModel(label: "ESC", vk: 27, xPct: 0.06, yPct: 0.16)
    ]
}

// MARK: - Theme

enum VipTheme {
    static let canvas = Color(red: 0.949, green: 0.965, blue: 0.988)
    static let card = Color.white
    static let subtleBg = Color(red: 0.973, green: 0.980, blue: 0.988)
    static let border = Color(red: 0.886, green: 0.910, blue: 0.941)
    static let textMain = Color(red: 0.059, green: 0.090, blue: 0.165)
    static let textSub = Color(red: 0.392, green: 0.455, blue: 0.545)

    static let royalBlue = Color(red: 0.145, green: 0.388, blue: 0.922)
    static let skyCyan = Color(red: 0.055, green: 0.647, blue: 0.914)
    static let indigo = Color(red: 0.310, green: 0.275, blue: 0.898)
    static let emerald = Color(red: 0.063, green: 0.725, blue: 0.506)
    static let amberGold = Color(red: 0.961, green: 0.620, blue: 0.043)
    static let rose = Color(red: 0.937, green: 0.267, blue: 0.267)

    static let heroGradient = LinearGradient(
        colors: [
            Color(red: 0.086, green: 0.467, blue: 0.949),
            Color(red: 0.216, green: 0.333, blue: 0.937),
            Color(red: 0.388, green: 0.255, blue: 0.914)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let primaryBtnGradient = LinearGradient(
        colors: [royalBlue, indigo],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let goldBadgeGradient = LinearGradient(
        colors: [Color(red: 0.984, green: 0.749, blue: 0.141), Color(red: 0.918, green: 0.345, blue: 0.047)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

enum VipHaptics {
    static func light() {
        let g = UIImpactFeedbackGenerator(style: .light)
        g.impactOccurred()
    }

    static func medium() {
        let g = UIImpactFeedbackGenerator(style: .medium)
        g.impactOccurred()
    }

    static func success() {
        let g = UINotificationFeedbackGenerator()
        g.notificationOccurred(.success)
    }
}

struct VipCardModifier: ViewModifier {
    var padding: CGFloat = 16
    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(VipTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(VipTheme.border, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.045), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func vipCard(padding: CGFloat = 16) -> some View {
        modifier(VipCardModifier(padding: padding))
    }
}

// MARK: - App Entrypoint

final class OrientationController: ObservableObject {
    static let shared = OrientationController()
    static var allowedMask: UIInterfaceOrientationMask = .allButUpsideDown

    static func rotate(to orientation: UIInterfaceOrientation) {
        if #available(iOS 16.0, *) {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
            let mask: UIInterfaceOrientationMask = (orientation == .landscapeRight || orientation == .landscapeLeft) ? .landscape : .portrait
            try? scene.requestGeometryUpdate(.iOS(interfaceOrientations: mask))
        } else {
            UIDevice.current.setValue(orientation.rawValue, forKey: "orientation")
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }
}

final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return OrientationController.allowedMask
    }
}

@main
struct OmniLinkProApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var client = OmniLinkClient()

    var body: some Scene {
        WindowGroup {
            ZStack {
                if client.isConnected {
                    RemoteSessionView(client: client)
                        .transition(.opacity)
                } else {
                    HomeView(client: client)
                        .preferredColorScheme(.light)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.22), value: client.isConnected)
        }
    }
}

// MARK: - QR Camera & Photo Library Decoder

enum QrPhotoDecoder {
    static func decode(from image: UIImage) -> String? {
        if let cgImage = image.cgImage {
            var found: String? = nil
            let req = VNDetectBarcodesRequest { request, _ in
                if let results = request.results as? [VNBarcodeObservation] {
                    for obs in results where obs.symbology == .qr {
                        if let str = obs.payloadStringValue, !str.isEmpty {
                            found = str
                            break
                        }
                    }
                }
            }
            req.symbologies = [.qr]
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([req])
            if let f = found { return f }
        }

        if let ciImage = CIImage(image: image) ?? (image.cgImage.map { CIImage(cgImage: $0) }) {
            let detector = CIDetector(
                ofType: CIDetectorTypeQRCode,
                context: nil,
                options: [CIDetectorAccuracy: CIDetectorAccuracyHigh]
            )
            if let features = detector?.features(in: ciImage) as? [CIQRCodeFeature] {
                for feat in features {
                    if let msg = feat.messageString, !msg.isEmpty {
                        return msg
                    }
                }
            }
        }
        return nil
    }
}

struct QrScannerSheet: View {
    @Environment(\.dismiss) private var dismiss
    var onScanned: (String) -> Void

    @State private var torchOn = false
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    @State private var showNoQrAlert = false

    var body: some View {
        ZStack {
            QrCameraPreview(torchOn: $torchOn) { code in
                VipHaptics.success()
                onScanned(code)
                dismiss()
            }
            .ignoresSafeArea()

            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Label("Đóng", systemImage: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(VipTheme.textMain)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(Color.white.opacity(0.92))
                            .clipShape(Capsule())
                    }

                    Spacer()

                    Button {
                        torchOn.toggle()
                    } label: {
                        Image(systemName: torchOn ? "flashlight.on.fill" : "flashlight.off.fill")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(torchOn ? VipTheme.amberGold : VipTheme.textMain)
                            .padding(10)
                            .background(Color.white.opacity(0.92))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)

                Spacer()

                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [VipTheme.skyCyan, .white, VipTheme.royalBlue], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 3.5
                    )
                    .frame(width: 248, height: 248)
                    .shadow(color: VipTheme.royalBlue.opacity(0.5), radius: 18)

                Text("Hướng camera vào mã QR trên màn hình PC\nhoặc chọn ảnh chụp mã QR từ Thư viện")
                    .font(.system(size: 13.5, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.black.opacity(0.58))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.top, 20)

                Spacer()

                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    HStack(spacing: 10) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 18, weight: .bold))
                        Text("Chọn Ảnh Mã QR Từ Thư Viện")
                            .font(.system(size: 15, weight: .bold))
                    }
                    .foregroundColor(VipTheme.royalBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(color: Color.black.opacity(0.28), radius: 14, x: 0, y: 6)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let item = newItem else { return }
            Task {
                let rawData = try? await item.loadTransferable(type: Data.self)
                await MainActor.run {
                    selectedPhotoItem = nil
                    if let data = rawData,
                       let uiImg = UIImage(data: data),
                       let qrString = QrPhotoDecoder.decode(from: uiImg) {
                        VipHaptics.success()
                        onScanned(qrString)
                        dismiss()
                    } else {
                        showNoQrAlert = true
                    }
                }
            }
        }
        .alert("Không tìm thấy mã QR", isPresented: $showNoQrAlert) {
            Button("Thử ảnh khác", role: .cancel) { }
        } message: {
            Text("Không nhận diện được mã QR trong bức ảnh vừa chọn. Hãy chọn ảnh rõ nét chứa mã QR của OmniLink Pro.")
        }
    }
}

struct QrCameraPreview: UIViewControllerRepresentable {
    @Binding var torchOn: Bool
    var onFound: (String) -> Void

    func makeUIViewController(context: Context) -> ScannerVC {
        let vc = ScannerVC()
        vc.onFound = onFound
        return vc
    }

    func updateUIViewController(_ uiViewController: ScannerVC, context: Context) {
        uiViewController.setTorch(torchOn)
    }

    final class ScannerVC: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
        var onFound: ((String) -> Void)?
        private let session = AVCaptureSession()
        private var previewLayer: AVCaptureVideoPreviewLayer?
        private var didEmit = false

        override func viewDidLoad() {
            super.viewDidLoad()
            view.backgroundColor = .black

            guard let device = AVCaptureDevice.default(for: .video),
                  let input = try? AVCaptureDeviceInput(device: device),
                  session.canAddInput(input) else { return }
            session.addInput(input)

            let output = AVCaptureMetadataOutput()
            if session.canAddOutput(output) {
                session.addOutput(output)
                output.setMetadataObjectsDelegate(self, queue: .main)
                if output.availableMetadataObjectTypes.contains(.qr) {
                    output.metadataObjectTypes = [.qr]
                }
            }

            let layer = AVCaptureVideoPreviewLayer(session: session)
            layer.videoGravity = .resizeAspectFill
            layer.frame = view.bounds
            view.layer.addSublayer(layer)
            previewLayer = layer

            DispatchQueue.global(qos: .userInitiated).async {
                self.session.startRunning()
            }
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            previewLayer?.frame = view.bounds
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            if session.isRunning {
                DispatchQueue.global(qos: .background).async {
                    self.session.stopRunning()
                }
            }
        }

        func setTorch(_ on: Bool) {
            guard let dev = AVCaptureDevice.default(for: .video), dev.hasTorch else { return }
            try? dev.lockForConfiguration()
            dev.torchMode = on ? .on : .off
            dev.unlockForConfiguration()
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
            guard !didEmit,
                  let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                  let val = obj.stringValue, !val.isEmpty else { return }
            didEmit = true
            session.stopRunning()
            onFound?(val)
        }
    }
}

// MARK: - OmniLinkClient v4.0 ULTRA SVIP+

final class OmniLinkClient: ObservableObject {
    @Published var savedHosts: [SavedHost] = []
    @Published var gamepadButtons: [GamepadButtonModel] = GamepadButtonModel.defaultLayout

    @Published var isConnected: Bool = false
    @Published var isConnecting: Bool = false
    @Published var connectionError: String? = nil
    @Published var toastMessage: String? = nil

    @Published var role: String = "admin"
    @Published var canControl: Bool = true
    @Published var currentFrame: UIImage? = nil
    @Published var currentSource: String = "mon:0"
    @Published var targetFps: Int = 45
    @Published var scalePercent: Int = 75
    @Published var jpegQuality: Int = 68

    @Published var ecoModeOn: Bool = false
    @Published var gyroEnabled: Bool = false
    @Published var virtualMouseBarOn: Bool = true
    @Published var dragLockDown: Bool = false
    @Published var remoteProcesses: [RemoteProcessItem] = []
    @Published var terminalOutput: String = "Sẵn sàng chạy lệnh từ xa trên máy chủ PC..."

    @Published var monitors: [MonitorItem] = []
    @Published var windows: [WindowItem] = []
    @Published var syncTargets: [Int64] = []
    @Published var macros: [MacroItem] = []
    @Published var sharedFiles: [SharedFileItem] = []
    @Published var telemetry = TelemetryState()
    @Published var clipboardText: String = ""

    private var wsTask: URLSessionWebSocketTask?
    private var urlSession: URLSession?
    private var pingTimer: Timer?
    private var activeHttpBase: String = ""
    private var activePin: String = ""
    private var frameCounter: Int = 0
    private var lastFpsTimestamp: CFTimeInterval = CACurrentMediaTime()

    private let audioEngine = AVAudioEngine()
    private let audioPlayer = AVAudioPlayerNode()
    private var audioAttached = false
    private let pcmFormat = AVAudioFormat(standardFormatWithSampleRate: 16000, channels: 1)!

    private let motionManager = CMMotionManager()
    private var savedPreEcoConfig: (Int, Int, Int) = (45, 75, 68)

    private let hostsKey = "omnilink_saved_hosts_v40"
    private let gpKey = "omnilink_gamepad_v40"

    init() {
        loadSavedState()
    }

    func loadSavedState() {
        if let data = UserDefaults.standard.data(forKey: hostsKey) ?? UserDefaults.standard.data(forKey: "omnilink_saved_hosts_v32"),
           let decoded = try? JSONDecoder().decode([SavedHost].self, from: data) {
            savedHosts = decoded
        }
        if let gpData = UserDefaults.standard.data(forKey: gpKey) ?? UserDefaults.standard.data(forKey: "omnilink_gamepad_v32"),
           let decodedGp = try? JSONDecoder().decode([GamepadButtonModel].self, from: gpData) {
            gamepadButtons = decodedGp
        }
    }

    func saveHosts() {
        if let data = try? JSONEncoder().encode(savedHosts) {
            UserDefaults.standard.set(data, forKey: hostsKey)
        }
    }

    func saveGamepad() {
        if let data = try? JSONEncoder().encode(gamepadButtons) {
            UserDefaults.standard.set(data, forKey: gpKey)
        }
    }

    func applyGamepadPreset(_ preset: [GamepadButtonModel], name: String) {
        gamepadButtons = preset
        saveGamepad()
        VipHaptics.light()
        showToast("Đã nạp bố cục tay cầm: \(name)")
    }

    func upsertHost(name: String, endpoint: String, pin: String, mac: String = "") -> SavedHost {
        let cleanEp = endpoint.trimmingCharacters(in: .whitespacesAndNewlines)
        if let idx = savedHosts.firstIndex(where: { $0.endpoint.caseInsensitiveCompare(cleanEp) == .orderedSame }) {
            savedHosts[idx].pin = pin
            if !name.isEmpty { savedHosts[idx].name = name }
            if !mac.isEmpty { savedHosts[idx].macAddress = mac }
            savedHosts[idx].lastConnected = Date()
            saveHosts()
            return savedHosts[idx]
        } else {
            let host = SavedHost(
                name: name.isEmpty ? (cleanEp.contains("trycloudflare") ? "PC Cloud SVIP+" : "PC \(cleanEp)") : name,
                endpoint: cleanEp,
                pin: pin,
                macAddress: mac,
                lastConnected: Date()
            )
            savedHosts.insert(host, at: 0)
            saveHosts()
            return host
        }
    }

    func deleteHost(_ host: SavedHost) {
        savedHosts.removeAll { $0.id == host.id }
        saveHosts()
    }

    static func parseScannedQr(_ raw: String) -> (endpoint: String, pin: String)? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if let comp = URLComponents(string: trimmed), let host = comp.host {
            let scheme = (comp.scheme ?? "http").lowercased()
            let portPart = comp.port != nil ? ":\(comp.port!)" : ""
            let base = "\(scheme)://\(host)\(portPart)"
            let pin = comp.queryItems?.first(where: { $0.name.lowercased() == "pin" })?.value ?? ""
            return (base, pin)
        }
        return (trimmed, "")
    }

    private func buildEndpoints(from rawEndpoint: String) -> (httpBase: String, wsUrl: URL)? {
        var s = rawEndpoint.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.lowercased().hasPrefix("http://") && !s.lowercased().hasPrefix("https://") {
            s = "http://" + s
        }
        guard var comp = URLComponents(string: s), comp.host != nil else { return nil }
        comp.path = ""
        comp.query = nil
        guard let httpUrl = comp.url else { return nil }
        let httpBase = httpUrl.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))

        var wsComp = comp
        wsComp.scheme = (comp.scheme?.lowercased() == "https") ? "wss" : "ws"
        wsComp.path = "/ws"
        guard let wsUrl = wsComp.url else { return nil }
        return (httpBase, wsUrl)
    }

    func connect(endpoint: String, pin: String, hostLabel: String = "") {
        disconnect()

        let cleanPin = pin.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanPin.isEmpty else {
            connectionError = "Vui lòng nhập mã PIN máy chủ."
            return
        }
        guard let resolved = buildEndpoints(from: endpoint) else {
            connectionError = "Địa chỉ máy chủ không hợp lệ."
            return
        }

        activeHttpBase = resolved.httpBase
        activePin = cleanPin
        isConnecting = true
        connectionError = nil

        _ = upsertHost(name: hostLabel, endpoint: resolved.httpBase, pin: cleanPin)

        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = 15
        let session = URLSession(configuration: cfg)
        urlSession = session

        let task = session.webSocketTask(with: resolved.wsUrl)
        task.maximumMessageSize = 16 * 1024 * 1024
        wsTask = task
        task.resume()

        let devName = UIDevice.current.name + " (iOS Ultra v4.0)"
        sendJson([
            "type": "auth",
            "pin": cleanPin,
            "device": devName
        ])

        receiveNextMessage()
        startPingLoop()
    }

    func disconnect() {
        setGyroMouse(false)
        stopLocalAudioEngine()
        pingTimer?.invalidate()
        pingTimer = nil
        wsTask?.cancel(with: .goingAway, reason: nil)
        wsTask = nil
        urlSession?.invalidateAndCancel()
        urlSession = nil
        DispatchQueue.main.async {
            self.isConnected = false
            self.isConnecting = false
            self.currentFrame = nil
            self.ecoModeOn = false
            self.dragLockDown = false
        }
    }

    private func startPingLoop() {
        pingTimer?.invalidate()
        lastFpsTimestamp = CACurrentMediaTime()
        frameCounter = 0

        pingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, self.isConnected else { return }
            let now = CACurrentMediaTime()
            let elapsed = max(0.1, now - self.lastFpsTimestamp)
            let fps = Int(round(Double(self.frameCounter) / elapsed))
            self.frameCounter = 0
            self.lastFpsTimestamp = now

            DispatchQueue.main.async {
                self.telemetry.fps = fps
            }

            let tMs = Int64(CACurrentMediaTime() * 1000.0)
            self.sendJson(["type": "ping_req", "t": tMs])
        }
    }

    private func receiveNextMessage() {
        guard let task = wsTask else { return }
        task.receive { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .failure(let err):
                DispatchQueue.main.async {
                    if self.isConnecting {
                        self.connectionError = "Không thể kết nối tới PC: \(err.localizedDescription)"
                    }
                    self.isConnecting = false
                    self.isConnected = false
                }
            case .success(let message):
                switch message {
                case .data(let data):
                    self.handleBinaryPacket(data)
                case .string(let text):
                    self.handleTextMessage(text)
                @unknown default:
                    break
                }
                self.receiveNextMessage()
            }
        }
    }

    private func handleBinaryPacket(_ data: Data) {
        guard data.count > 4 else { return }
        let s = data.startIndex
        let magic = data[s]

        if magic == 0x01 {
            guard data.count > 10 else { return }
            let b0 = UInt32(data[s + 5])
            let b1 = UInt32(data[s + 6]) << 8
            let b2 = UInt32(data[s + 7]) << 16
            let b3 = UInt32(data[s + 8]) << 24
            let ts = b0 | b1 | b2 | b3
            sendJson(["type": "frame_ack", "ts": Int64(ts)])

            let jpegData = data.subdata(in: (s + 9)..<data.endIndex)
            guard let img = UIImage(data: jpegData) else { return }

            frameCounter += 1
            DispatchQueue.main.async {
                self.currentFrame = img
            }
        } else if magic == 0x02 {
            playPcm16AudioPacket(data)
        }
    }

    func togglePcAudio() {
        let target = !telemetry.audioOn
        if target {
            startLocalAudioEngine()
        } else {
            stopLocalAudioEngine()
        }
        telemetry.audioOn = target
        sendJson(["type": "audio_toggle", "enable": target])
    }

    private func startLocalAudioEngine() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)

            if !audioAttached {
                audioEngine.attach(audioPlayer)
                audioEngine.connect(audioPlayer, to: audioEngine.mainMixerNode, format: pcmFormat)
                audioAttached = true
            }
            if !audioEngine.isRunning {
                try audioEngine.start()
            }
            if !audioPlayer.isPlaying {
                audioPlayer.play()
            }
        } catch {
            showToast("Không thể khởi tạo loa iPhone: \(error.localizedDescription)")
        }
    }

    private func stopLocalAudioEngine() {
        if audioAttached {
            audioPlayer.stop()
            audioEngine.stop()
        }
    }

    private func playPcm16AudioPacket(_ data: Data) {
        guard audioAttached, audioEngine.isRunning else { return }
        let sampleCount = (data.count - 1) / 2
        guard sampleCount > 0,
              let pcmBuf = AVAudioPCMBuffer(pcmFormat: pcmFormat, frameCapacity: AVAudioFrameCount(sampleCount)),
              let ch = pcmBuf.floatChannelData?[0] else { return }

        pcmBuf.frameLength = AVAudioFrameCount(sampleCount)
        data.withUnsafeBytes { raw in
            guard let base = raw.baseAddress else { return }
            let ptr = base.advanced(by: 1).assumingMemoryBound(to: UInt8.self)
            for i in 0..<sampleCount {
                let lo = UInt16(ptr[i * 2])
                let hi = UInt16(ptr[i * 2 + 1]) << 8
                let sample = Int16(bitPattern: lo | hi)
                ch[i] = Float(sample) / 32768.0
            }
        }
        audioPlayer.scheduleBuffer(pcmBuf, completionHandler: nil)
    }

    func setGyroMouse(_ enable: Bool) {
        if enable {
            guard motionManager.isDeviceMotionAvailable else {
                showToast("Thiết bị không hỗ trợ cảm biến Gyroscope")
                return
            }
            gyroEnabled = true
            motionManager.deviceMotionUpdateInterval = 1.0 / 40.0
            motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
                guard let self = self, self.gyroEnabled, let m = motion else { return }
                let dx = Int(round(-m.rotationRate.z * 22.0))
                let dy = Int(round(-m.rotationRate.x * 22.0))
                if abs(dx) >= 1 || abs(dy) >= 1 {
                    self.sendMouse(act: "relmove", dx: dx, dy: dy)
                }
            }
            showToast("🧭 Đã BẬT Chuột Nghiêng Không Trung (Gyro Air-Mouse)")
        } else {
            if gyroEnabled {
                motionManager.stopDeviceMotionUpdates()
                gyroEnabled = false
            }
        }
    }

    func toggleEcoMode() {
        ecoModeOn.toggle()
        if ecoModeOn {
            savedPreEcoConfig = (targetFps, scalePercent, jpegQuality)
            targetFps = 8
            scalePercent = 40
            jpegQuality = 46
            applyStreamConfig()
            showToast("🌱 Đã BẬT Eco AFK (Siêu tiết kiệm Pin & 4G < 25KB/s)")
        } else {
            targetFps = savedPreEcoConfig.0
            scalePercent = savedPreEcoConfig.1
            jpegQuality = savedPreEcoConfig.2
            applyStreamConfig()
            showToast("⚡ Đã quay lại chế độ Stream tốc độ cao")
        }
    }

    private func handleTextMessage(_ text: String) {
        guard let data = text.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = dict["type"] as? String else { return }

        DispatchQueue.main.async {
            switch type {
            case "auth_fail":
                self.isConnecting = false
                self.isConnected = false
                self.connectionError = (dict["reason"] as? String) ?? "Sai mã PIN hoặc Phòng Khách đang tắt."
                self.disconnect()

            case "auth_ok":
                VipHaptics.success()
                self.isConnecting = false
                self.isConnected = true
                self.role = (dict["role"] as? String) ?? "admin"
                self.canControl = (dict["canControl"] as? Bool) ?? true
                self.targetFps = (dict["fps"] as? Int) ?? 45
                self.scalePercent = (dict["scale"] as? Int) ?? 75
                self.jpegQuality = (dict["quality"] as? Int) ?? 68
                self.parseSourcesDictionary(dict)
                self.showToast("Đã kết nối OmniLink Pro v4.0 (\(self.role.uppercased()))")

            case "sources":
                self.parseSourcesDictionary(dict)

            case "pong_res":
                if let sentMs = dict["t"] as? Int64 {
                    let nowMs = Int64(CACurrentMediaTime() * 1000.0)
                    self.telemetry.pingMs = max(1, Int(nowMs - sentMs))
                }

            case "telemetry":
                self.telemetry.cpu = (dict["cpu"] as? Int) ?? 0
                self.telemetry.ram = (dict["ram"] as? Int) ?? 0
                self.telemetry.mbps = (dict["mbps"] as? Double) ?? 0.0
                self.telemetry.privacyOn = (dict["privacy"] as? Bool) ?? false
                self.telemetry.keepAwakeOn = (dict["keepAwake"] as? Bool) ?? false
                self.telemetry.audioOn = (dict["audio"] as? Bool) ?? self.telemetry.audioOn
                self.telemetry.macroRunning = (dict["macro"] as? Bool) ?? false
                self.telemetry.macroRecording = (dict["macroRec"] as? Bool) ?? false
                self.telemetry.autoClickOn = (dict["autoclick"] as? Bool) ?? false
                self.telemetry.syncCount = (dict["syncCount"] as? Int) ?? 0

            case "proc_list_res":
                if let pArr = dict["processes"],
                   let pData = try? JSONSerialization.data(withJSONObject: pArr),
                   let decoded = try? JSONDecoder().decode([RemoteProcessItem].self, from: pData) {
                    self.remoteProcesses = decoded
                }

            case "term_res":
                self.terminalOutput = (dict["output"] as? String) ?? "(Trống)"

            case "clipboard":
                let clip = (dict["text"] as? String) ?? ""
                self.clipboardText = clip
                UIPasteboard.general.string = clip
                self.showToast("Đã chép Clipboard từ PC sang iPhone")

            case "toast":
                if let msg = dict["text"] as? String {
                    self.showToast(msg)
                }

            default:
                break
            }
        }
    }

    private func parseSourcesDictionary(_ dict: [String: Any]) {
        if let monArr = dict["monitors"],
           let monData = try? JSONSerialization.data(withJSONObject: monArr),
           let decodedM = try? JSONDecoder().decode([MonitorItem].self, from: monData) {
            monitors = decodedM
        }
        if let winArr = dict["windows"],
           let winData = try? JSONSerialization.data(withJSONObject: winArr),
           let decodedW = try? JSONDecoder().decode([WindowItem].self, from: winData) {
            windows = decodedW
        }
        if let syncArr = dict["syncTargets"] as? [NSNumber] {
            syncTargets = syncArr.map { $0.int64Value }
        }
        if let macArr = dict["macros"],
           let macData = try? JSONSerialization.data(withJSONObject: macArr),
           let decodedMac = try? JSONDecoder().decode([MacroItem].self, from: macData) {
            macros = decodedMac
        }
    }

    func showToast(_ msg: String) {
        DispatchQueue.main.async {
            self.toastMessage = msg
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                if self.toastMessage == msg {
                    self.toastMessage = nil
                }
            }
        }
    }

    func sendJson(_ obj: [String: Any]) {
        guard let task = wsTask,
              let data = try? JSONSerialization.data(withJSONObject: obj),
              let str = String(data: data, encoding: .utf8) else { return }
        task.send(.string(str)) { _ in }
    }

    func applyStreamConfig(paused: Bool = false) {
        sendJson([
            "type": "config",
            "source": currentSource,
            "fps": targetFps,
            "scale": scalePercent,
            "quality": jpegQuality,
            "paused": paused
        ])
    }

    func refreshSources() { sendJson(["type": "list_sources"]) }

    func focusWindow(_ hwnd: Int64) {
        currentSource = "win:\(hwnd)"
        sendJson(["type": "focus_win", "hwnd": hwnd])
        applyStreamConfig(paused: false)
    }

    func toggleSyncWindow(_ hwnd: Int64) {
        if let idx = syncTargets.firstIndex(of: hwnd) {
            syncTargets.remove(at: idx)
        } else {
            syncTargets.append(hwnd)
        }
        sendJson(["type": "sync_set", "hwnds": syncTargets])
    }

    func arrangeHostGrid() {
        let emuHwnds = windows.filter { $0.IsEmulator }.map { $0.Hwnd }
        let targets = !emuHwnds.isEmpty ? emuHwnds : syncTargets
        guard !targets.isEmpty else {
            showToast("Hãy chọn ít nhất 1 cửa sổ Đồng bộ hoặc mở Giả lập")
            return
        }
        sendJson(["type": "arrange_grid", "hwnds": targets, "cols": 0])
        showToast("Đã xếp ô lưới \(targets.count) cửa sổ trên màn hình PC")
    }

    func sendMouse(act: String, x: Double = 0.5, y: Double = 0.5, dx: Int = 0, dy: Int = 0, wheel: Int = 0, btn: String = "left") {
        guard canControl else { return }
        sendJson([
            "type": "mouse",
            "act": act,
            "x": max(0.0, min(1.0, x)),
            "y": max(0.0, min(1.0, y)),
            "dx": dx,
            "dy": dy,
            "wheel": wheel,
            "btn": btn
        ])
    }

    func sendKey(vk: Int, mode: String = "press") {
        guard canControl else { return }
        sendJson(["type": "key", "vk": vk, "mode": mode])
    }

    func sendCombo(_ vks: [Int]) {
        guard canControl else { return }
        sendJson(["type": "combo", "vks": vks])
    }

    func sendUnicodeText(_ text: String) {
        guard canControl, !text.isEmpty else { return }
        sendJson(["type": "text", "text": text])
        showToast("Đã gõ văn bản lên PC")
    }

    func toggleAutoClick(intervalMs: Int) {
        sendJson(["type": "autoclick_toggle", "interval": max(25, intervalMs), "jitter": 30])
    }

    func toggleMacroRecording(name: String) {
        if telemetry.macroRecording {
            sendJson(["type": "macro_rec_stop", "name": name])
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { self.refreshSources() }
        } else {
            sendJson(["type": "macro_rec_start", "source": currentSource])
        }
    }

    func playMacro(id: String) { sendJson(["type": "macro_play", "id": id, "source": currentSource]) }
    func stopMacro() { sendJson(["type": "macro_stop"]) }
    func togglePrivacyCurtain() { sendJson(["type": "privacy_toggle"]) }
    func toggleKeepAwake() { sendJson(["type": "keep_awake_toggle"]) }
    func cleanHostRam() { sendJson(["type": "clean_ram"]) }
    func sendPower(_ cmd: String) { sendJson(["type": "power", "cmd": cmd]) }

    func triggerStreamDeck(act: String, target: String = "") {
        VipHaptics.medium()
        sendJson(["type": "stream_deck", "act": act, "target": target])
    }

    func fetchRemoteProcesses() {
        sendJson(["type": "proc_list"])
    }

    func killRemoteProcess(pid: Int) {
        VipHaptics.medium()
        sendJson(["type": "proc_kill", "pid": pid])
    }

    func sendPcBannerMessage(text: String, speakTts: Bool) {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        VipHaptics.medium()
        sendJson(["type": "pc_msg", "text": text, "tts": speakTts])
    }

    func runRemoteTerminal(cmd: String) {
        let trimmed = cmd.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        terminalOutput = "⏳ Đang thực thi: \(trimmed)..."
        sendJson(["type": "term_exec", "cmd": trimmed])
    }

    func pullClipboard() { sendJson(["type": "clipboard_get"]) }

    func pushClipboard(_ text: String) {
        let val = text.isEmpty ? (UIPasteboard.general.string ?? "") : text
        sendJson(["type": "clipboard_set", "text": val])
        showToast("Đã đẩy Clipboard lên PC")
    }

    func captureUltraHdScreenshotToPhotos() {
        let encPin = activePin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encSrc = currentSource.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "mon:0"
        guard let url = URL(string: "\(activeHttpBase)/api/screenshot?pin=\(encPin)&source=\(encSrc)") else { return }

        showToast("📸 Đang chụp ảnh màn hình PC độ phân giải gốc 100%...")
        URLSession.shared.dataTask(with: url) { [weak self] data, _, err in
            if let err = err {
                self?.showToast("Lỗi chụp ảnh: \(err.localizedDescription)")
                return
            }
            guard let data = data, let img = UIImage(data: data) else {
                self?.showToast("Không nhận được dữ liệu ảnh từ PC")
                return
            }
            DispatchQueue.main.async {
                UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
                VipHaptics.success()
                self?.showToast("✅ Đã lưu ảnh PC Ultra-HD vào Album Ảnh iPhone!")
            }
        }.resume()
    }

    func thumbnailUrl(for hwnd: Int64, tick: Int) -> URL? {
        let encPin = activePin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "\(activeHttpBase)/api/thumb?pin=\(encPin)&hwnd=\(hwnd)&t=\(tick)")
    }

    func downloadFileUrl(name: String) -> URL? {
        let encPin = activePin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        return URL(string: "\(activeHttpBase)/api/download?pin=\(encPin)&name=\(encName)")
    }

    func fetchSharedFiles() {
        let encPin = activePin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "\(activeHttpBase)/api/files?pin=\(encPin)") else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data = data,
                  let res = try? JSONDecoder().decode(SharedFilesResponse.self, from: data) else { return }
            DispatchQueue.main.async {
                self?.sharedFiles = res.files ?? []
            }
        }.resume()
    }

    func uploadLocalFile(fileUrl: URL) {
        let accessed = fileUrl.startAccessingSecurityScopedResource()
        defer { if accessed { fileUrl.stopAccessingSecurityScopedResource() } }

        guard let fileData = try? Data(contentsOf: fileUrl) else {
            showToast("Không đọc được file đã chọn")
            return
        }
        let name = fileUrl.lastPathComponent
        let encPin = activePin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "\(activeHttpBase)/api/upload?pin=\(encPin)&name=\(encName)") else { return }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/octet-stream", forHTTPHeaderField: "Content-Type")
        showToast("Đang tải \(name) lên PC...")

        URLSession.shared.uploadTask(with: req, from: fileData) { [weak self] data, _, err in
            if let err = err {
                self?.showToast("Lỗi tải file: \(err.localizedDescription)")
                return
            }
            if let data = data,
               let res = try? JSONDecoder().decode(GenericApiResponse.self, from: data),
               res.ok == true {
                self?.showToast("Đã tải lên PC: \(name)")
                self?.fetchSharedFiles()
            } else {
                self?.showToast("Tải file thất bại")
            }
        }.resume()
    }

    func installApkOnHost(name: String) {
        let encPin = activePin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let encName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "\(activeHttpBase)/api/install-apk?pin=\(encPin)&name=\(encName)") else { return }

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        showToast("Đang đẩy APK sang Giả lập qua ADB...")

        URLSession.shared.dataTask(with: req) { [weak self] data, _, _ in
            if let data = data,
               let res = try? JSONDecoder().decode(GenericApiResponse.self, from: data) {
                self?.showToast(res.message ?? (res.ok == true ? "Cài APK thành công!" : "Lỗi ADB"))
            }
        }.resume()
    }

    func sendWakeOnLan(macAddress: String, broadcastIp: String = "255.255.255.255") {
        let clean = macAddress
            .replacingOccurrences(of: ":", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: ".", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard clean.count == 12 else {
            showToast("Địa chỉ MAC phải gồm 12 ký tự Hex")
            return
        }

        var macBytes = [UInt8]()
        var idx = clean.startIndex
        for _ in 0..<6 {
            let next = clean.index(idx, offsetBy: 2)
            guard let b = UInt8(clean[idx..<next], radix: 16) else {
                showToast("Địa chỉ MAC không hợp lệ")
                return
            }
            macBytes.append(b)
            idx = next
        }

        var packet = [UInt8](repeating: 0xFF, count: 6)
        for _ in 0..<16 { packet.append(contentsOf: macBytes) }

        let host = NWEndpoint.Host(broadcastIp)
        let port = NWEndpoint.Port(rawValue: 9)!
        let conn = NWConnection(host: host, port: port, using: .udp)
        conn.stateUpdateHandler = { state in
            if case .ready = state {
                conn.send(content: Data(packet), completion: .contentProcessed { _ in
                    conn.cancel()
                })
            }
        }
        conn.start(queue: .global())
        VipHaptics.medium()
        showToast("Đã phát gói Magic Packet đánh thức \(macAddress)")
    }
}
