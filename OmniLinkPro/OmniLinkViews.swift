import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

// MARK: - HomeView v4.0 ULTRA SVIP+

struct HomeView: View {
    @ObservedObject var client: OmniLinkClient

    @State private var showScanner = false
    @State private var showManualSheet = false
    @State private var homePhotoItem: PhotosPickerItem? = nil
    @State private var showInvalidQrAlert = false

    @State private var hostName = ""
    @State private var endpointInput = ""
    @State private var pinInput = ""
    @State private var macInput = ""

    var body: some View {
        NavigationView {
            ZStack {
                VipTheme.canvas.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        heroHeaderCard

                        if client.isConnecting {
                            connectingCard
                        }

                        if let err = client.connectionError {
                            errorBanner(err)
                        }

                        savedHostsSection

                        vipFeatureGrid
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 34)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showScanner) {
                QrScannerSheet { scanned in
                    handleDecodedQrString(scanned)
                }
            }
            .sheet(isPresented: $showManualSheet) {
                manualConnectSheet
            }
            .onChange(of: homePhotoItem) { newItem in
                guard let item = newItem else { return }
                Task {
                    let rawData = try? await item.loadTransferable(type: Data.self)
                    await MainActor.run {
                        homePhotoItem = nil
                        if let data = rawData,
                           let img = UIImage(data: data),
                           let code = QrPhotoDecoder.decode(from: img) {
                            VipHaptics.success()
                            handleDecodedQrString(code)
                        } else {
                            showInvalidQrAlert = true
                        }
                    }
                }
            }
            .alert("Không tìm thấy mã QR", isPresented: $showInvalidQrAlert) {
                Button("Đóng", role: .cancel) { }
            } message: {
                Text("Không phát hiện mã QR trong bức ảnh bạn chọn. Hãy chọn ảnh chụp rõ mã QR trên phần mềm OmniLink Pro.")
            }
        }
        .navigationViewStyle(.stack)
    }

    private func handleDecodedQrString(_ scanned: String) {
        if let parsed = OmniLinkClient.parseScannedQr(scanned) {
            endpointInput = parsed.endpoint
            if !parsed.pin.isEmpty {
                pinInput = parsed.pin
                client.connect(endpoint: parsed.endpoint, pin: parsed.pin)
            } else {
                showManualSheet = true
            }
        }
    }

    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                HStack(spacing: 11) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(Color.white.opacity(0.22))
                            .frame(width: 46, height: 46)
                        Image(systemName: "bolt.horizontal.icloud.fill")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 3) {
                        HStack(spacing: 7) {
                            Text("OmniLink Pro")
                                .font(.system(size: 21, weight: .heavy))
                                .foregroundColor(.white)
                            Text("ULTRA v4.0")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(VipTheme.goldBadgeGradient)
                                .clipShape(Capsule())
                        }
                        Text("60FPS Video • Live PC Audio • Đa Giả Lập & Stream Deck")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.9))
                    }
                }
                Spacer()
            }

            HStack(spacing: 10) {
                Button {
                    VipHaptics.medium()
                    showScanner = true
                } label: {
                    HStack(spacing: 7) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 17, weight: .bold))
                        Text("Quét Camera QR")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(VipTheme.royalBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                }

                PhotosPicker(selection: $homePhotoItem, matching: .images) {
                    HStack(spacing: 7) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 16, weight: .bold))
                        Text("Chọn Ảnh QR")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Color.white.opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(Color.white.opacity(0.45), lineWidth: 1.2)
                    )
                }
            }

            Button {
                VipHaptics.light()
                showManualSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "link.badge.plus")
                        .font(.system(size: 14, weight: .bold))
                    Text("Nhập Địa Chỉ IP / Link Cloud & Mã PIN Thủ Công")
                        .font(.system(size: 12.5, weight: .bold))
                }
                .foregroundColor(Color.white.opacity(0.95))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(Color.black.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
            }
        }
        .padding(18)
        .background(VipTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: VipTheme.royalBlue.opacity(0.28), radius: 16, x: 0, y: 8)
    }

    private var connectingCard: some View {
        HStack(spacing: 12) {
            ProgressView().tint(VipTheme.royalBlue)
            Text("Đang mở luồng 60FPS & kênh âm thanh bảo mật tới PC...")
                .font(.system(size: 13.5, weight: .semibold))
                .foregroundColor(VipTheme.royalBlue)
            Spacer()
        }
        .vipCard(padding: 14)
    }

    private func errorBanner(_ msg: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(VipTheme.rose)
            Text(msg)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(VipTheme.textMain)
            Spacer()
        }
        .padding(13)
        .background(VipTheme.rose.opacity(0.09))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(VipTheme.rose.opacity(0.35), lineWidth: 1)
        )
    }

    private var savedHostsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Máy Tính Của Tôi", systemImage: "desktopcomputer")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(VipTheme.textMain)
                Spacer()
                Text("\(client.savedHosts.count) thiết bị")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(VipTheme.textSub)
            }

            if client.savedHosts.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "qrcode")
                        .font(.system(size: 34))
                        .foregroundColor(VipTheme.royalBlue.opacity(0.7))
                    Text("Chưa có máy tính nào được lưu")
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(VipTheme.textMain)
                    Text("Quét trực tiếp mã QR trên màn hình PC hoặc bấm [Chọn Ảnh QR] từ ảnh chụp màn hình trong Thư viện.")
                        .font(.system(size: 12.5))
                        .foregroundColor(VipTheme.textSub)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .vipCard(padding: 22)
            } else {
                ForEach(client.savedHosts) { host in
                    savedHostCard(host)
                }
            }
        }
    }

    private func savedHostCard(_ host: SavedHost) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(VipTheme.royalBlue.opacity(0.1))
                        .frame(width: 44, height: 44)
                    Image(systemName: host.isCloud ? "icloud.and.arrow.up.fill" : "wifi")
                        .font(.system(size: 19, weight: .bold))
                        .foregroundColor(VipTheme.royalBlue)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(host.name)
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(VipTheme.textMain)
                        Text(host.isCloud ? "CLOUD 4G/WAN" : "WIFI LAN")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(host.isCloud ? VipTheme.indigo : VipTheme.emerald)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background((host.isCloud ? VipTheme.indigo : VipTheme.emerald).opacity(0.12))
                            .clipShape(Capsule())
                    }
                    Text(host.endpoint)
                        .font(.system(size: 12))
                        .foregroundColor(VipTheme.textSub)
                        .lineLimit(1)
                }

                Spacer()

                Menu {
                    Button {
                        hostName = host.name
                        endpointInput = host.endpoint
                        pinInput = host.pin
                        macInput = host.macAddress
                        showManualSheet = true
                    } label: {
                        Label("Chỉnh sửa thông tin", systemImage: "pencil")
                    }
                    if !host.macAddress.isEmpty {
                        Button {
                            client.sendWakeOnLan(macAddress: host.macAddress)
                        } label: {
                            Label("Bật nguồn Wake-on-LAN", systemImage: "power")
                        }
                    }
                    Button(role: .destructive) {
                        client.deleteHost(host)
                    } label: {
                        Label("Xóa máy này", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(VipTheme.textSub.opacity(0.7))
                }
            }

            HStack(spacing: 10) {
                Button {
                    VipHaptics.medium()
                    client.connect(endpoint: host.endpoint, pin: host.pin, hostLabel: host.name)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                            .font(.system(size: 12, weight: .bold))
                        Text("Kết Nối Điều Khiển 60FPS")
                            .font(.system(size: 13.5, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(VipTheme.primaryBtnGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                }

                if !host.macAddress.isEmpty {
                    Button {
                        client.sendWakeOnLan(macAddress: host.macAddress)
                    } label: {
                        Label("Bật Máy", systemImage: "bolt.fill")
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundColor(VipTheme.indigo)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(VipTheme.indigo.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
                    }
                }
            }
        }
        .vipCard(padding: 15)
    }

    private var vipFeatureGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Hệ Sinh Thái Tính Năng Ultra Pro VIP v4.0", systemImage: "crown.fill")
                .font(.system(size: 15.5, weight: .bold))
                .foregroundColor(VipTheme.textMain)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 11) {
                featureTile(icon: "speaker.wave.3.fill", color: VipTheme.royalBlue, title: "Âm Thanh PC Live", desc: "Nghe trực tiếp tiếng game & PC trên loa iPhone")
                featureTile(icon: "square.grid.3x3.topleft.filled", color: VipTheme.indigo, title: "Stream Deck Pro", desc: "Bảng mở nhanh App, Web, LDPlayer 1 chạm")
                featureTile(icon: "memorychip.fill", color: VipTheme.emerald, title: "Task Mgr & Dọn RAM", desc: "Giải phóng hàng GB RAM & tắt tiến trình treo")
                featureTile(icon: "camera.aperture", color: VipTheme.skyCyan, title: "Chụp Ultra-HD", desc: "Lưu ảnh màn hình PC nét gốc 100% vào iPhone")
                featureTile(icon: "gyroscope", color: VipTheme.amberGold, title: "Gyro Air-Mouse", desc: "Nghiêng điện thoại để di chuột & ngắm bắn")
                featureTile(icon: "square.grid.2x2.fill", color: VipTheme.royalBlue, title: "Đa Giả Lập SVIP", desc: "Xem lưới & đồng bộ chuột/phím không giới hạn")
                featureTile(icon: "terminal.fill", color: VipTheme.indigo, title: "Terminal & Đọc Loa", desc: "Chạy lệnh từ xa & phát giọng nói AI ra loa PC")
                featureTile(icon: "cup.and.saucer.fill", color: VipTheme.rose, title: "Chống Ngủ & Che Màn", desc: "Giữ PC thức 24/7, tắt điện màn hình chống nhìn")
            }
        }
    }

    private func featureTile(icon: String, color: Color, title: String, desc: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 34, height: 34)
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(color)
            }
            Text(title)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(VipTheme.textMain)
            Text(desc)
                .font(.system(size: 11))
                .foregroundColor(VipTheme.textSub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .vipCard(padding: 13)
    }

    private var manualConnectSheet: some View {
        NavigationView {
            Form {
                Section(header: Text("THÔNG TIN MÁY TÍNH PC")) {
                    TextField("Tên gợi nhớ (VD: PC Phòng Làm Việc)", text: $hostName)
                    TextField("Link Cloud hoặc IP:Port (VD: 192.168.50.204:8765)", text: $endpointInput)
                        .keyboardType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    SecureField("Mã PIN (6 chữ số)", text: $pinInput)
                        .keyboardType(.numberPad)
                }

                Section(header: Text("WAKE-ON-LAN (TÙY CHỌN BẬT MÁY TỪ XA)")) {
                    TextField("Địa chỉ MAC (VD: AA:BB:CC:11:22:33)", text: $macInput)
                        .autocapitalization(.allCharacters)
                        .disableAutocorrection(true)
                }

                Section {
                    Button {
                        showManualSheet = false
                        if !macInput.isEmpty {
                            _ = client.upsertHost(name: hostName, endpoint: endpointInput, pin: pinInput, mac: macInput)
                        }
                        client.connect(endpoint: endpointInput, pin: pinInput, hostLabel: hostName)
                    } label: {
                        HStack {
                            Spacer()
                            Text("Lưu & Kết Nối Ngay")
                                .font(.system(size: 15, weight: .bold))
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Thêm Kết Nối PC")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Đóng") { showManualSheet = false }
                }
            }
        }
    }
}

// MARK: - RemoteSessionView v4.0 ULTRA SVIP+

struct RemoteSessionView: View {
    @ObservedObject var client: OmniLinkClient

    enum ActiveSheet: Identifiable {
        case multiGrid, quality, vipHub, keyboard, macro, files
        var id: Int { hashValue }
    }

    @State private var activeSheet: ActiveSheet? = nil
    @State private var vipTabIndex: Int = 0
    @State private var hudExpanded: Bool = true
    @State private var isLandscape: Bool = false
    @State private var touchMode: String = "direct"
    @State private var showGamepad: Bool = false
    @State private var editGamepad: Bool = false
    @State private var showAddKeyAlert: Bool = false
    @State private var newKeyLabel: String = ""

    @State private var zoomScale: CGFloat = 1.0
    @State private var lastZoom: CGFloat = 1.0
    @State private var isDraggingTouch: Bool = false
    @State private var lastTrackPt: CGPoint = .zero
    @State private var trackMoved: Bool = false

    @State private var unicodeInput: String = ""
    @State private var autoClickMs: String = "250"
    @State private var newMacroName: String = ""
    @State private var customDeckUrl: String = ""
    @State private var pcBannerText: String = ""
    @State private var speakBannerVoice: Bool = true
    @State private var terminalCmd: String = ""
    @State private var showFileImporter: Bool = false
    @State private var gridThumbTick: Int = 1

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color(red: 0.06, green: 0.08, blue: 0.13)
                    .ignoresSafeArea()

                videoInteractiveStage(in: geo.size)

                if showGamepad {
                    gamepadOverlay(in: geo.size)
                }

                if client.virtualMouseBarOn && !showGamepad {
                    HStack {
                        Spacer()
                        floatingVirtualMouseBar
                            .padding(.trailing, 8)
                    }
                }

                VStack {
                    topFloatingHud
                    Spacer()
                    bottomFloatingDock
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)

                if let toast = client.toastMessage {
                    VStack {
                        Text(toast)
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundColor(VipTheme.textMain)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.white.opacity(0.97))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(VipTheme.royalBlue.opacity(0.45), lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.2), radius: 10, x: 0, y: 4)
                            .padding(.top, 54)
                        Spacer()
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
        .statusBar(hidden: isLandscape)
        .sheet(item: $activeSheet) { sheet in
            Group {
                switch sheet {
                case .multiGrid: multiWindowGridSheet
                case .quality: qualitySheet
                case .vipHub: vipCommandCenterSheet
                case .keyboard: keyboardSheet
                case .macro: macroSheet
                case .files: filesAndSystemSheet
                }
            }
            .preferredColorScheme(.light)
        }
        .fileImporter(isPresented: $showFileImporter, allowedContentTypes: [.item]) { res in
            if case .success(let url) = res {
                client.uploadLocalFile(fileUrl: url)
            }
        }
        .alert("Thêm Nút Phím Mới", isPresented: $showAddKeyAlert) {
            TextField("Ký tự phím (VD: 1, 2, G, Z, TAB)", text: $newKeyLabel)
            Button("Thêm") {
                let lbl = newKeyLabel.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
                guard !lbl.isEmpty else { return }
                let vk: Int
                if lbl == "TAB" { vk = 9 }
                else if lbl == "SPACE" { vk = 32 }
                else if lbl == "ESC" { vk = 27 }
                else { vk = Int(lbl.unicodeScalars.first?.value ?? 65) }
                client.gamepadButtons.append(GamepadButtonModel(label: lbl, vk: vk, xPct: 0.48, yPct: 0.50))
                client.saveGamepad()
                newKeyLabel = ""
            }
            Button("Hủy", role: .cancel) { newKeyLabel = "" }
        }
    }

    private func videoInteractiveStage(in containerSize: CGSize) -> some View {
        ZStack {
            if let img = client.currentFrame {
                let fitted = aspectFitRect(imageSize: img.size, in: containerSize)
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.medium)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: fitted.width, height: fitted.height)
                    .scaleEffect(zoomScale)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { val in
                                handlePointerChanged(val.location, frameSize: fitted.size)
                            }
                            .onEnded { val in
                                handlePointerEnded(val.location, frameSize: fitted.size)
                            }
                    )
                    .simultaneousGesture(
                        MagnificationGesture()
                            .onChanged { val in
                                zoomScale = max(1.0, min(3.8, lastZoom * val))
                            }
                            .onEnded { _ in
                                lastZoom = zoomScale
                            }
                    )
                    .simultaneousGesture(
                        LongPressGesture(minimumDuration: 0.62)
                            .onEnded { _ in
                                if touchMode == "direct" {
                                    VipHaptics.medium()
                                    client.sendMouse(act: "click", x: 0.5, y: 0.5, btn: "right")
                                    client.showToast("Chuột phải")
                                }
                            }
                    )
            } else {
                VStack(spacing: 12) {
                    ProgressView().scaleEffect(1.3).tint(.white)
                    Text("Đang đồng bộ luồng hình ảnh 60FPS...")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white.opacity(0.85))
                }
            }
        }
    }

    private func aspectFitRect(imageSize: CGSize, in box: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0, box.width > 0, box.height > 0 else {
            return CGRect(origin: .zero, size: box)
        }
        let scale = min(box.width / imageSize.width, box.height / imageSize.height)
        let w = imageSize.width * scale
        let h = imageSize.height * scale
        return CGRect(x: (box.width - w) / 2, y: (box.height - h) / 2, width: w, height: h)
    }

    private func handlePointerChanged(_ loc: CGPoint, frameSize: CGSize) {
        if touchMode == "trackpad" {
            if !isDraggingTouch {
                isDraggingTouch = true
                lastTrackPt = loc
                trackMoved = false
                return
            }
            let dx = Int((loc.x - lastTrackPt.x) * 1.65)
            let dy = Int((loc.y - lastTrackPt.y) * 1.65)
            if abs(dx) > 1 || abs(dy) > 1 {
                trackMoved = true
                lastTrackPt = loc
                client.sendMouse(act: "relmove", dx: dx, dy: dy)
            }
            return
        }

        let nx = Double(max(0, min(1, loc.x / max(1, frameSize.width))))
        let ny = Double(max(0, min(1, loc.y / max(1, frameSize.height))))
        if !isDraggingTouch {
            isDraggingTouch = true
            VipHaptics.light()
            client.sendMouse(act: "down", x: nx, y: ny, btn: "left")
        } else {
            client.sendMouse(act: "move", x: nx, y: ny, btn: "left")
        }
    }

    private func handlePointerEnded(_ loc: CGPoint, frameSize: CGSize) {
        if touchMode == "trackpad" {
            if isDraggingTouch && !trackMoved {
                VipHaptics.light()
                client.sendMouse(act: "click", x: 0.5, y: 0.5, btn: "left")
            }
            isDraggingTouch = false
            return
        }
        guard isDraggingTouch else { return }
        isDraggingTouch = false
        let nx = Double(max(0, min(1, loc.x / max(1, frameSize.width))))
        let ny = Double(max(0, min(1, loc.y / max(1, frameSize.height))))
        client.sendMouse(act: "up", x: nx, y: ny, btn: "left")
    }

    private var floatingVirtualMouseBar: some View {
        VStack(spacing: 6) {
            miniSideBtn(label: "Trái", active: false) {
                client.sendMouse(act: "click", x: 0.5, y: 0.5, btn: "left")
            }
            miniSideBtn(label: "Kéo", active: client.dragLockDown) {
                client.dragLockDown.toggle()
                client.sendMouse(act: client.dragLockDown ? "down" : "up", x: 0.5, y: 0.5, btn: "left")
            }
            miniSideBtn(label: "Phải", active: false) {
                client.sendMouse(act: "click", x: 0.5, y: 0.5, btn: "right")
            }
            miniSideBtn(label: "▲", active: false) {
                client.sendMouse(act: "wheel", x: 0.5, y: 0.5, wheel: 120)
            }
            miniSideBtn(label: "▼", active: false) {
                client.sendMouse(act: "wheel", x: 0.5, y: 0.5, wheel: -120)
            }
            miniSideBtn(label: "🔍+", active: zoomScale > 1.05) {
                zoomScale = min(3.8, zoomScale + 0.45)
                lastZoom = zoomScale
            }
            if zoomScale > 1.05 {
                miniSideBtn(label: "1:1", active: false) {
                    zoomScale = 1.0
                    lastZoom = 1.0
                }
            }
            miniSideBtn(label: "🧭", active: client.gyroEnabled) {
                client.setGyroMouse(!client.gyroEnabled)
            }
        }
        .padding(5)
        .background(Color.white.opacity(0.88))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(VipTheme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.16), radius: 8)
    }

    private func miniSideBtn(label: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            VipHaptics.light()
            action()
        } label: {
            Text(label)
                .font(.system(size: 10.5, weight: .heavy))
                .foregroundColor(active ? .white : VipTheme.textMain)
                .frame(width: 36, height: 29)
                .background(active ? VipTheme.royalBlue : VipTheme.subtleBg)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
    }

    private var topFloatingHud: some View {
        HStack(spacing: 6) {
            Button {
                withAnimation(.spring(response: 0.25)) { hudExpanded.toggle() }
            } label: {
                HStack(spacing: 5) {
                    Circle().fill(VipTheme.emerald).frame(width: 8, height: 8)
                    Text("\(client.telemetry.fps) FPS")
                        .font(.system(size: 11.5, weight: .heavy))
                        .foregroundColor(VipTheme.textMain)
                }
            }

            if hudExpanded {
                Text("\(client.telemetry.pingMs)ms")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(VipTheme.royalBlue)

                if client.telemetry.syncCount > 0 {
                    Text("SYNC \(client.telemetry.syncCount)")
                        .font(.system(size: 10, weight: .black))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(VipTheme.indigo)
                        .clipShape(Capsule())
                }

                Spacer(minLength: 2)

                Button {
                    VipHaptics.medium()
                    client.togglePcAudio()
                } label: {
                    Image(systemName: client.telemetry.audioOn ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(client.telemetry.audioOn ? .white : VipTheme.textMain)
                        .padding(6)
                        .background(client.telemetry.audioOn ? VipTheme.emerald : VipTheme.subtleBg)
                        .clipShape(Circle())
                }

                Button {
                    VipHaptics.light()
                    client.toggleEcoMode()
                } label: {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(client.ecoModeOn ? .white : VipTheme.emerald)
                        .padding(6)
                        .background(client.ecoModeOn ? VipTheme.emerald : VipTheme.emerald.opacity(0.12))
                        .clipShape(Circle())
                }

                Button {
                    VipHaptics.light()
                    client.refreshSources()
                    gridThumbTick += 1
                    activeSheet = .multiGrid
                } label: {
                    Label("Đa Tab", systemImage: "square.grid.2x2.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(VipTheme.royalBlue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(VipTheme.royalBlue.opacity(0.12))
                        .clipShape(Capsule())
                }

                Button {
                    isLandscape.toggle()
                    OrientationController.rotate(to: isLandscape ? .landscapeRight : .portrait)
                } label: {
                    Image(systemName: "rotate.right.fill")
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(VipTheme.textMain)
                        .padding(6)
                        .background(VipTheme.subtleBg)
                        .clipShape(Circle())
                }

                Button {
                    OrientationController.rotate(to: .portrait)
                    client.disconnect()
                } label: {
                    Image(systemName: "power")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                        .padding(6)
                        .background(VipTheme.rose)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, 11)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.94))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(VipTheme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 3)
    }

    private var bottomFloatingDock: some View {
        HStack(spacing: 4) {
            dockButton(icon: "slider.horizontal.3", title: "Luồng", active: false) {
                client.refreshSources()
                activeSheet = .quality
            }
            dockButton(icon: "gamecontroller.fill", title: "Tay cầm", active: showGamepad) {
                showGamepad.toggle()
            }
            dockButton(icon: "crown.fill", title: "VIP Hub", active: client.telemetry.keepAwakeOn) {
                client.fetchRemoteProcesses()
                activeSheet = .vipHub
            }
            dockButton(icon: "keyboard.fill", title: "Phím/Gõ", active: false) {
                activeSheet = .keyboard
            }
            dockButton(icon: "wand.and.stars", title: "Macro", active: client.telemetry.autoClickOn || client.telemetry.macroRunning) {
                activeSheet = .macro
            }
            dockButton(icon: "camera.on.rectangle.fill", title: "Ảnh/File", active: client.telemetry.privacyOn) {
                client.fetchSharedFiles()
                activeSheet = .files
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(VipTheme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.18), radius: 12, x: 0, y: 4)
    }

    private func dockButton(icon: String, title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            VipHaptics.light()
            action()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 14.5, weight: .bold))
                Text(title)
                    .font(.system(size: 9.5, weight: .bold))
                    .lineLimit(1)
            }
            .foregroundColor(active ? .white : VipTheme.textMain)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(active ? AnyShapeStyle(VipTheme.primaryBtnGradient) : AnyShapeStyle(Color.clear))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func gamepadOverlay(in size: CGSize) -> some View {
        ZStack {
            VStack {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 7) {
                        presetChip("FPS") { client.applyGamepadPreset(GamepadButtonModel.fpsPreset, name: "FPS Bắn Súng") }
                        presetChip("MOBA") { client.applyGamepadPreset(GamepadButtonModel.mobaPreset, name: "MOBA / Liên Minh") }
                        presetChip("Giả Lập") { client.applyGamepadPreset(GamepadButtonModel.emulatorMmoPreset, name: "Giả Lập MMO") }
                        presetChip("Cơ bản") { client.applyGamepadPreset(GamepadButtonModel.defaultLayout, name: "Cơ bản") }

                        Divider().frame(height: 14)

                        Button(editGamepad ? "Lưu vị trí" : "Sửa nút") {
                            editGamepad.toggle()
                            client.saveGamepad()
                        }
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(editGamepad ? .white : VipTheme.royalBlue)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 4)
                        .background(editGamepad ? VipTheme.amberGold : VipTheme.royalBlue.opacity(0.12))
                        .clipShape(Capsule())

                        Button("+ Phím") { showAddKeyAlert = true }
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(VipTheme.indigo)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                }
                .background(Color.white.opacity(0.93))
                .clipShape(Capsule())
                .padding(.horizontal, 16)
                .padding(.top, 52)
                Spacer()
            }

            ForEach($client.gamepadButtons) { $btn in
                GamepadCircleKey(
                    model: $btn,
                    containerSize: size,
                    isEditing: editGamepad,
                    onKeyEvent: { down in
                        if down { VipHaptics.light() }
                        client.sendKey(vk: btn.vk, mode: down ? "down" : "up")
                    },
                    onDelete: {
                        client.gamepadButtons.removeAll { $0.id == btn.id }
                        client.saveGamepad()
                    },
                    onSaveLayout: { client.saveGamepad() }
                )
            }
        }
    }

    private func presetChip(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(VipTheme.textMain)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(VipTheme.subtleBg)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(VipTheme.border, lineWidth: 1))
        }
    }

    private var vipCommandCenterSheet: some View {
        NavigationView {
            VStack(spacing: 0) {
                Picker("Chuyên mục VIP", selection: $vipTabIndex) {
                    Text("Stream Deck").tag(0)
                    Text("Task & RAM").tag(1)
                    Text("Loa & Nhắn").tag(2)
                    Text("Terminal").tag(3)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 14) {
                        if vipTabIndex == 0 {
                            streamDeckSection
                        } else if vipTabIndex == 1 {
                            taskManagerAndRamSection
                        } else if vipTabIndex == 2 {
                            audioAndDesktopMessageSection
                        } else {
                            terminalAndPowerSection
                        }
                    }
                    .padding(16)
                }
                .background(VipTheme.canvas)
            }
            .navigationTitle("👑 Trung Tâm Ultra Pro VIP")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { activeSheet = nil }
                }
            }
        }
    }

    private var streamDeckSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("BẢNG ĐIỀU KHIỂN NHANH STREAM DECK 1 CHẠM")
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(VipTheme.textSub)

            let deckItems: [(String, String, Color, String)] = [
                ("⚡ Dọn Tối Ưu RAM", "bolt.shield.fill", VipTheme.emerald, "clean_ram"),
                ("📱 Mở Giả Lập", "apps.iphone", VipTheme.royalBlue, "ldplayer"),
                ("📊 Task Manager", "cpu.fill", VipTheme.indigo, "taskmgr"),
                ("📁 File Explorer", "folder.fill", VipTheme.amberGold, "explorer"),
                ("🌐 Mở Trình Duyệt", "safari.fill", VipTheme.skyCyan, "browser"),
                ("💻 Mở PowerShell", "terminal.fill", VipTheme.textMain, "cmd"),
                ("✂️ Cắt Ảnh Màn Hình", "scissors", VipTheme.rose, "snip"),
                ("🖥️ Hiện Desktop", "menubar.dock.rectangle", VipTheme.royalBlue, "desktop"),
                ("🧮 Máy Tính Calc", "plus.forwardslash.minus", VipTheme.indigo, "calc")
            ]

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(0..<deckItems.count, id: \.self) { i in
                    Button {
                        client.triggerStreamDeck(act: deckItems[i].3)
                    } label: {
                        VStack(spacing: 8) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .fill(deckItems[i].2.opacity(0.14))
                                    .frame(width: 42, height: 42)
                                Image(systemName: deckItems[i].1)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(deckItems[i].2)
                            }
                            Text(deckItems[i].0)
                                .font(.system(size: 11.5, weight: .bold))
                                .foregroundColor(VipTheme.textMain)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 6)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(VipTheme.border))
                    }
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Mở nhanh Trang Web hoặc Phần mềm bất kỳ trên PC")
                    .font(.system(size: 13, weight: .bold))
                HStack(spacing: 8) {
                    TextField("VD: youtube.com hoặc notepad.exe", text: $customDeckUrl)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                    Button("Mở Web") {
                        client.triggerStreamDeck(act: "open_url", target: customDeckUrl)
                        customDeckUrl = ""
                    }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(VipTheme.royalBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                    Button("Chạy App") {
                        client.triggerStreamDeck(act: "run_app", target: customDeckUrl)
                        customDeckUrl = ""
                    }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(VipTheme.indigo)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .vipCard(padding: 13)
        }
    }

    private var taskManagerAndRamSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("CPU \(client.telemetry.cpu)%  •  RAM \(client.telemetry.ram)%")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(VipTheme.royalBlue)
                    Text("Dọn Working-Set giải phóng RAM khi treo nhiều tab giả lập")
                        .font(.system(size: 11.5))
                        .foregroundColor(VipTheme.textSub)
                }
                Spacer()
                Button {
                    VipHaptics.medium()
                    client.cleanHostRam()
                } label: {
                    Label("Dọn RAM", systemImage: "bolt.fill")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(VipTheme.emerald)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .vipCard(padding: 14)

            HStack {
                Text("TIẾN TRÌNH ĐANG CHẠY TRÊN PC (\(client.remoteProcesses.count))")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundColor(VipTheme.textSub)
                Spacer()
                Button("Làm mới") { client.fetchRemoteProcesses() }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(VipTheme.royalBlue)
            }

            ForEach(client.remoteProcesses) { proc in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(proc.Title.isEmpty ? proc.Name : "\(proc.Title) (\(proc.Name))")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(VipTheme.textMain)
                            .lineLimit(1)
                        Text("PID: \(proc.Pid)  •  RAM: \(String(format: "%.1f", proc.RamMb)) MB")
                            .font(.system(size: 11.5))
                            .foregroundColor(VipTheme.textSub)
                    }
                    Spacer()
                    Button("Buộc Đóng") {
                        client.killRemoteProcess(pid: proc.Pid)
                    }
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(VipTheme.rose)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(VipTheme.rose.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .vipCard(padding: 11)
            }
        }
    }

    private var audioAndDesktopMessageSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("🔊 Truyền Âm Thanh PC Trực Tiếp Sang iPhone")
                        .font(.system(size: 14.5, weight: .bold))
                    Text("Nghe tiếng game, thông báo giả lập và nhạc từ PC theo thời gian thực")
                        .font(.system(size: 12))
                        .foregroundColor(VipTheme.textSub)
                }
                Spacer()
                Button(client.telemetry.audioOn ? "Đang Bật (Tắt)" : "Bật Loa PC") {
                    VipHaptics.medium()
                    client.togglePcAudio()
                }
                .font(.system(size: 12.5, weight: .bold))
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(client.telemetry.audioOn ? VipTheme.emerald : VipTheme.royalBlue)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .vipCard(padding: 14)

            VStack(alignment: .leading, spacing: 10) {
                Text("💬 Hiển Thị Thông Báo Lên Màn Hình PC & Phát Giọng Nói Ra Loa PC")
                    .font(.system(size: 14, weight: .bold))
                TextField("Nhập lời nhắn muốn hiện / đọc lên ở máy tính...", text: $pcBannerText)
                    .textFieldStyle(.roundedBorder)
                Toggle("Đọc thành tiếng nói trên loa máy tính (TTS)", isOn: $speakBannerVoice)
                    .font(.system(size: 13, weight: .semibold))
                Button {
                    client.sendPcBannerMessage(text: pcBannerText, speakTts: speakBannerVoice)
                    pcBannerText = ""
                } label: {
                    HStack {
                        Spacer()
                        Label("Gửi Thông Báo Lên PC Ngay", systemImage: "paperplane.fill")
                            .font(.system(size: 14, weight: .bold))
                        Spacer()
                    }
                    .foregroundColor(.white)
                    .padding(.vertical, 11)
                    .background(VipTheme.primaryBtnGradient)
                    .clipShape(RoundedRectangle(cornerRadius: 11))
                }
            }
            .vipCard(padding: 14)
        }
    }

    private var terminalAndPowerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(spacing: 10) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("☕ Chống Ngủ Máy 24/7 (Caffeine AFK)")
                            .font(.system(size: 14, weight: .bold))
                        Text("Ngăn Windows tự Sleep khi treo nhiều giả lập qua đêm")
                            .font(.system(size: 11.5))
                            .foregroundColor(VipTheme.textSub)
                    }
                    Spacer()
                    Button(client.telemetry.keepAwakeOn ? "Đang Bật" : "Bật Ngay") {
                        VipHaptics.medium()
                        client.toggleKeepAwake()
                    }
                    .font(.system(size: 12.5, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 13)
                    .padding(.vertical, 8)
                    .background(client.telemetry.keepAwakeOn ? VipTheme.emerald : VipTheme.indigo)
                    .clipShape(RoundedRectangle(cornerRadius: 9))
                }

                Divider()

                HStack(spacing: 8) {
                    Button("🌑 Tắt Điện Màn PC") { client.sendPower("monitor_off") }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(VipTheme.indigo)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(VipTheme.indigo.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 9))

                    Button("☀️ Bật Màn PC") { client.sendPower("monitor_on") }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(VipTheme.royalBlue)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(VipTheme.royalBlue.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 9))

                    Button("🔄 Reboot 1p") { client.sendPower("reboot_1m") }
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(VipTheme.amberGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 9)
                        .background(VipTheme.amberGold.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                }
            }
            .vipCard(padding: 14)

            VStack(alignment: .leading, spacing: 8) {
                Text("💻 Remote PowerShell / ADB Console")
                    .font(.system(size: 14, weight: .bold))
                HStack(spacing: 8) {
                    TextField("VD: ipconfig hoặc tasklist", text: $terminalCmd)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                    Button("Chạy") {
                        client.runRemoteTerminal(cmd: terminalCmd)
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(VipTheme.royalBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }

                ScrollView {
                    Text(client.terminalOutput)
                        .font(.system(size: 11.5, design: .monospaced))
                        .foregroundColor(Color(red: 0.85, green: 0.95, blue: 1.0))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                }
                .frame(height: 165)
                .background(Color(red: 0.06, green: 0.09, blue: 0.16))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .vipCard(padding: 14)
        }
    }

    private var multiWindowGridSheet: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    HStack(spacing: 8) {
                        Button {
                            client.currentSource = "mon:0"
                            client.applyStreamConfig(paused: false)
                            activeSheet = nil
                        } label: {
                            Label("Màn Hình Chính PC", systemImage: "display")
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(VipTheme.primaryBtnGradient)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        Button {
                            client.arrangeHostGrid()
                        } label: {
                            Label("Xếp Lưới Trên PC", systemImage: "rectangle.grid.2x2.fill")
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(VipTheme.indigo)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 9)
                                .background(VipTheme.indigo.opacity(0.12))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(client.windows) { win in
                            let synced = client.syncTargets.contains(win.Hwnd)
                            VStack(alignment: .leading, spacing: 8) {
                                AsyncImage(url: client.thumbnailUrl(for: win.Hwnd, tick: gridThumbTick)) { phase in
                                    switch phase {
                                    case .success(let image):
                                        image.resizable().aspectRatio(16/9, contentMode: .fit)
                                    default:
                                        Rectangle()
                                            .fill(Color.black.opacity(0.85))
                                            .aspectRatio(16/9, contentMode: .fit)
                                            .overlay(ProgressView().tint(.white))
                                    }
                                }
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .onTapGesture {
                                    client.focusWindow(win.Hwnd)
                                    activeSheet = nil
                                }

                                Text((win.IsEmulator ? "📱 " : "🪟 ") + win.Title)
                                    .font(.system(size: 12.5, weight: .bold))
                                    .foregroundColor(VipTheme.textMain)
                                    .lineLimit(1)

                                HStack {
                                    Button {
                                        VipHaptics.light()
                                        client.toggleSyncWindow(win.Hwnd)
                                    } label: {
                                        Text(synced ? "✓ Đồng Bộ" : "Đồng Bộ")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundColor(synced ? .white : VipTheme.indigo)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 5)
                                            .background(synced ? VipTheme.indigo : VipTheme.indigo.opacity(0.1))
                                            .clipShape(RoundedRectangle(cornerRadius: 7))
                                    }
                                    Spacer()
                                    Button("Mở") {
                                        client.focusWindow(win.Hwnd)
                                        activeSheet = nil
                                    }
                                    .font(.system(size: 11.5, weight: .bold))
                                    .foregroundColor(VipTheme.royalBlue)
                                }
                            }
                            .vipCard(padding: 10)
                        }
                    }
                }
                .padding(16)
            }
            .background(VipTheme.canvas)
            .navigationTitle("Đa Giả Lập & Đồng Bộ SVIP")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Làm mới") {
                        client.refreshSources()
                        gridThumbTick += 1
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Xong") { activeSheet = nil }
                }
            }
        }
    }

    private var qualitySheet: some View {
        NavigationView {
            Form {
                Section(header: Text("NGUỒN PHÁT HÌNH ẢNH")) {
                    Picker("Nguồn phát", selection: $client.currentSource) {
                        ForEach(client.monitors) { m in
                            Text("🖥️ \(m.name)").tag(m.id)
                        }
                        ForEach(client.windows) { w in
                            Text("\(w.IsEmulator ? "📱" : "🪟") \(w.Title)").tag("win:\(w.Hwnd)")
                        }
                    }
                    .onChange(of: client.currentSource) { _ in client.applyStreamConfig() }
                }

                Section(header: Text("TỐC ĐỘ KHUNG HÌNH & ECO AFK 4G")) {
                    Toggle("🌱 Chế độ Eco AFK (Siêu tiết kiệm 4G & Pin)", isOn: Binding(
                        get: { client.ecoModeOn },
                        set: { _ in client.toggleEcoMode() }
                    ))

                    Picker("FPS", selection: $client.targetFps) {
                        Text("60 FPS").tag(60)
                        Text("45 FPS").tag(45)
                        Text("30 FPS").tag(30)
                        Text("15 FPS").tag(15)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: client.targetFps) { _ in client.applyStreamConfig() }

                    Picker("Độ phân giải", selection: $client.scalePercent) {
                        Text("100% Gốc").tag(100)
                        Text("75% HD+").tag(75)
                        Text("55% Nhẹ").tag(55)
                        Text("40% Eco").tag(40)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: client.scalePercent) { _ in client.applyStreamConfig() }

                    VStack(alignment: .leading) {
                        Text("Chất lượng nén JPEG: \(client.jpegQuality)%")
                            .font(.system(size: 13, weight: .semibold))
                        Slider(
                            value: Binding(
                                get: { Double(client.jpegQuality) },
                                set: { client.jpegQuality = Int($0) }
                            ),
                            in: 30...92,
                            step: 2
                        ) { editing in
                            if !editing { client.applyStreamConfig() }
                        }
                    }
                }

                Section(header: Text("CHUỘT ẢO, CON QUAY GYRO & CẢM ỨNG")) {
                    Picker("Kiểu chạm", selection: $touchMode) {
                        Text("Chạm Trực Tiếp (Giả lập / Game)").tag("direct")
                        Text("Bàn Di Chuột Trackpad (Desktop)").tag("trackpad")
                    }
                    Toggle("🖱️ Hiện thanh Chuột ảo & Zoom nhanh bên phải", isOn: $client.virtualMouseBarOn)
                    Toggle("🧭 Chuột nghiêng không trung (Gyro Air-Mouse)", isOn: Binding(
                        get: { client.gyroEnabled },
                        set: { client.setGyroMouse($0) }
                    ))
                }
            }
            .navigationTitle("Luồng Hình & Điều Khiển")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { activeSheet = nil }
                }
            }
        }
    }

    private var keyboardSheet: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 8) {
                        TextField("Gõ tiếng Việt có dấu gửi thẳng vào PC...", text: $unicodeInput)
                            .textFieldStyle(.roundedBorder)
                            .submitLabel(.send)
                            .onSubmit {
                                client.sendUnicodeText(unicodeInput)
                                unicodeInput = ""
                            }
                        Button("Gửi") {
                            client.sendUnicodeText(unicodeInput)
                            unicodeInput = ""
                        }
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(VipTheme.royalBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .vipCard(padding: 12)

                    let keys: [(String, () -> Void)] = [
                        ("ESC", { client.sendKey(vk: 27) }),
                        ("TAB", { client.sendKey(vk: 9) }),
                        ("ENTER", { client.sendKey(vk: 13) }),
                        ("⌫ XÓA", { client.sendKey(vk: 8) }),
                        ("SPACE", { client.sendKey(vk: 32) }),
                        ("WIN", { client.sendKey(vk: 91) }),
                        ("Alt+Tab", { client.sendCombo([18, 9]) }),
                        ("Win+D", { client.sendCombo([91, 68]) }),
                        ("Ctrl+C", { client.sendCombo([17, 67]) }),
                        ("Ctrl+V", { client.sendCombo([17, 86]) }),
                        ("Ctrl+A", { client.sendCombo([17, 65]) }),
                        ("Ctrl+Z", { client.sendCombo([17, 90]) }),
                        ("Ctrl+S", { client.sendCombo([17, 83]) }),
                        ("Alt+F4", { client.sendCombo([18, 115]) }),
                        ("▲ Lên", { client.sendKey(vk: 38) }),
                        ("▼ Xuống", { client.sendKey(vk: 40) }),
                        ("◄ Trái", { client.sendKey(vk: 37) }),
                        ("► Phải", { client.sendKey(vk: 39) }),
                        ("F1", { client.sendKey(vk: 112) }),
                        ("F2", { client.sendKey(vk: 113) }),
                        ("F5", { client.sendKey(vk: 116) }),
                        ("F11", { client.sendKey(vk: 122) }),
                        ("F12", { client.sendKey(vk: 123) }),
                        ("🔇 Tắt âm", { client.sendPower("vol_mute") })
                    ]

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), spacing: 8)], spacing: 8) {
                        ForEach(0..<keys.count, id: \.self) { idx in
                            Button {
                                VipHaptics.light()
                                keys[idx].1()
                            } label: {
                                Text(keys[idx].0)
                                    .font(.system(size: 12.5, weight: .bold))
                                    .foregroundColor(VipTheme.textMain)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(VipTheme.border, lineWidth: 1))
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(VipTheme.canvas)
            .navigationTitle("Bàn Phím Tiếng Việt & Phím Tắt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { activeSheet = nil }
                }
            }
        }
    }

    private var macroSheet: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Smart Auto-Clicker")
                                .font(.system(size: 15, weight: .bold))
                                .foregroundColor(VipTheme.textMain)
                            Text("Click tự động kèm độ lệch ngẫu nhiên chống kẹt")
                                .font(.system(size: 12))
                                .foregroundColor(VipTheme.textSub)
                        }
                        Spacer()
                        TextField("ms", text: $autoClickMs)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 72)
                        Button(client.telemetry.autoClickOn ? "Tắt" : "Bật") {
                            VipHaptics.medium()
                            client.toggleAutoClick(intervalMs: Int(autoClickMs) ?? 250)
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(client.telemetry.autoClickOn ? VipTheme.rose : VipTheme.royalBlue)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .vipCard(padding: 14)

                    HStack(spacing: 8) {
                        TextField("Tên Macro mới...", text: $newMacroName)
                            .textFieldStyle(.roundedBorder)
                        Button(client.telemetry.macroRecording ? "■ Lưu" : "● Ghi") {
                            VipHaptics.medium()
                            client.toggleMacroRecording(name: newMacroName)
                            newMacroName = ""
                        }
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(VipTheme.indigo)
                        .clipShape(RoundedRectangle(cornerRadius: 9))

                        Button("Dừng") { client.stopMacro() }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(VipTheme.rose)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 8)
                            .background(VipTheme.rose.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .vipCard(padding: 12)

                    ForEach(client.macros) { m in
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(m.Name)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(VipTheme.textMain)
                                Text("\(m.StepCount) bước • Lặp: \(m.LoopCount <= 0 ? "∞ AFK" : "\(m.LoopCount)")")
                                    .font(.system(size: 12))
                                    .foregroundColor(VipTheme.textSub)
                            }
                            Spacer()
                            Button("▶ Chạy") {
                                VipHaptics.light()
                                client.playMacro(id: m.Id)
                            }
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(VipTheme.emerald)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                        .vipCard(padding: 13)
                    }
                }
                .padding(16)
            }
            .background(VipTheme.canvas)
            .navigationTitle("Macro AFK & Auto-Clicker")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { activeSheet = nil }
                }
            }
        }
    }

    private var filesAndSystemSheet: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 14) {
                    Button {
                        VipHaptics.medium()
                        client.captureUltraHdScreenshotToPhotos()
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "camera.aperture")
                                .font(.system(size: 20, weight: .bold))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Chụp Màn Hình PC Ultra-HD Lưu Vào iPhone")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Chụp độ phân giải gốc 100% nét căng lưu thẳng vào Album Ảnh")
                                    .font(.system(size: 11.5))
                                    .opacity(0.9)
                            }
                            Spacer()
                        }
                        .foregroundColor(.white)
                        .padding(14)
                        .background(VipTheme.primaryBtnGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }

                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("🛡️ Che Màn Hình Chủ (Privacy Mode)")
                                .font(.system(size: 14.5, weight: .bold))
                                .foregroundColor(VipTheme.textMain)
                            Text("Tắt đen màn hình vật lý ở PC chống nhìn trộm")
                                .font(.system(size: 12))
                                .foregroundColor(VipTheme.textSub)
                        }
                        Spacer()
                        Button(client.telemetry.privacyOn ? "Đang Che (Tắt)" : "Bật Che") {
                            VipHaptics.medium()
                            client.togglePrivacyCurtain()
                        }
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(client.telemetry.privacyOn ? VipTheme.amberGold : VipTheme.indigo)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                    }
                    .vipCard(padding: 14)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Đồng Bộ Clipboard iPhone ↔ PC")
                            .font(.system(size: 13.5, weight: .bold))
                        HStack(spacing: 8) {
                            Button("Đọc từ PC sang iPhone") { client.pullClipboard() }
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(VipTheme.royalBlue)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(VipTheme.royalBlue.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 9))

                            Button("Dán từ iPhone lên PC") { client.pushClipboard("") }
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 9)
                                .background(VipTheme.royalBlue)
                                .clipShape(RoundedRectangle(cornerRadius: 9))
                        }
                    }
                    .vipCard(padding: 14)

                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text("Truyền File & Đẩy APK Giả Lập")
                                .font(.system(size: 14, weight: .bold))
                            Spacer()
                            Button { showFileImporter = true } label: {
                                Label("Tải File Lên PC", systemImage: "arrow.up.doc.fill")
                                    .font(.system(size: 12.5, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(VipTheme.indigo)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }

                        if client.sharedFiles.isEmpty {
                            Text("Thư mục chia sẻ trên PC đang trống.")
                                .font(.system(size: 12.5))
                                .foregroundColor(VipTheme.textSub)
                                .padding(.vertical, 8)
                        } else {
                            ForEach(client.sharedFiles) { f in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(f.name)
                                            .font(.system(size: 13, weight: .semibold))
                                            .lineLimit(1)
                                        Text("\(f.sizeKb) KB")
                                            .font(.system(size: 11))
                                            .foregroundColor(VipTheme.textSub)
                                    }
                                    Spacer()
                                    if f.isApk {
                                        Button("Cài APK") { client.installApkOnHost(name: f.name) }
                                            .font(.system(size: 11.5, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(VipTheme.indigo)
                                            .clipShape(RoundedRectangle(cornerRadius: 7))
                                    }
                                    if let dl = client.downloadFileUrl(name: f.name) {
                                        Link("Tải về", destination: dl)
                                            .font(.system(size: 11.5, weight: .bold))
                                            .foregroundColor(VipTheme.royalBlue)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(VipTheme.royalBlue.opacity(0.1))
                                            .clipShape(RoundedRectangle(cornerRadius: 7))
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                    }
                    .vipCard(padding: 14)
                }
                .padding(16)
            }
            .background(VipTheme.canvas)
            .navigationTitle("Chụp Ultra-HD, File & Bảo Mật")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Đóng") { activeSheet = nil }
                }
            }
        }
    }
}

private struct GamepadCircleKey: View {
    @Binding var model: GamepadButtonModel
    var containerSize: CGSize
    var isEditing: Bool
    var onKeyEvent: (Bool) -> Void
    var onDelete: () -> Void
    var onSaveLayout: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        Text(model.label)
            .font(.system(size: 11.5, weight: .heavy))
            .foregroundColor(isEditing ? VipTheme.textMain : .white)
            .frame(width: 54, height: 54)
            .background(
                Circle()
                    .fill(isEditing
                          ? VipTheme.amberGold.opacity(0.88)
                          : (isPressed ? VipTheme.royalBlue.opacity(0.8) : Color.black.opacity(0.46)))
            )
            .overlay(
                Circle().stroke(isEditing ? Color.white : VipTheme.skyCyan.opacity(0.85), lineWidth: 2)
            )
            .scaleEffect(isPressed ? 0.92 : 1.0)
            .position(
                x: max(30, min(containerSize.width - 30, model.xPct * containerSize.width)),
                y: max(30, min(containerSize.height - 30, model.yPct * containerSize.height))
            )
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { val in
                        if isEditing {
                            model.xPct = max(0.04, min(0.96, val.location.x / max(1, containerSize.width)))
                            model.yPct = max(0.08, min(0.92, val.location.y / max(1, containerSize.height)))
                        } else if !isPressed {
                            isPressed = true
                            onKeyEvent(true)
                        }
                    }
                    .onEnded { val in
                        if isEditing {
                            let dist = hypot(val.location.x - val.startLocation.x, val.location.y - val.startLocation.y)
                            if dist < 5 {
                                onDelete()
                            } else {
                                onSaveLayout()
                            }
                        } else if isPressed {
                            isPressed = false
                            onKeyEvent(false)
                        }
                    }
            )
    }
}
