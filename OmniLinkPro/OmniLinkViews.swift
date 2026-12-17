import SwiftUI
import UniformTypeIdentifiers

// MARK: - HomeView

struct HomeView: View {
    @ObservedObject var client: OmniLinkClient

    @State private var showScanner = false
    @State private var showManualSheet = false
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
                    .padding(.bottom, 32)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showScanner) {
                QrScannerSheet { scanned in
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
            }
            .sheet(isPresented: $showManualSheet) {
                manualConnectSheet
            }
        }
        .navigationViewStyle(.stack)
    }

    private var heroHeaderCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.22))
                            .frame(width: 44, height: 44)
                        Image(systemName: "bolt.horizontal.icloud.fill")
                            .font(.system(size: 21, weight: .bold))
                            .foregroundColor(.white)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 7) {
                            Text("OmniLink Pro")
                                .font(.system(size: 21, weight: .heavy))
                                .foregroundColor(.white)
                            Text("SVIP+")
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(.white)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(VipTheme.goldBadgeGradient)
                                .clipShape(Capsule())
                        }
                        Text("Remote PC & Đa Giả Lập 60FPS Native iOS")
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundColor(Color.white.opacity(0.88))
                    }
                }
                Spacer()
            }

            HStack(spacing: 10) {
                Button {
                    VipHaptics.medium()
                    showScanner = true
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 18, weight: .bold))
                        Text("Quét QR Kết Nối")
                            .font(.system(size: 14.5, weight: .bold))
                    }
                    .foregroundColor(VipTheme.royalBlue)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 13)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                }

                Button {
                    VipHaptics.light()
                    showManualSheet = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 16, weight: .bold))
                        Text("Nhập IP / Link")
                            .font(.system(size: 14, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 13)
                    .background(Color.white.opacity(0.18))
                    .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(Color.white.opacity(0.32), lineWidth: 1)
                    )
                }
            }
        }
        .padding(20)
        .background(VipTheme.heroGradient)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: VipTheme.royalBlue.opacity(0.28), radius: 16, x: 0, y: 8)
    }

    private var connectingCard: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(VipTheme.royalBlue)
            Text("Đang mở luồng hình ảnh 60FPS bảo mật tới máy chủ PC...")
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
                        .font(.system(size: 36))
                        .foregroundColor(VipTheme.royalBlue.opacity(0.65))
                    Text("Chưa có máy tính nào được lưu")
                        .font(.system(size: 14.5, weight: .bold))
                        .foregroundColor(VipTheme.textMain)
                    Text("Mở OmniLink Pro trên PC, đợi đèn xanh [CLOUD 4G / MỌI WI-FI SẴN SÀNG] rồi bấm [Quét QR Kết Nối] ở trên.")
                        .font(.system(size: 12.5))
                        .foregroundColor(VipTheme.textSub)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .vipCard(padding: 24)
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
            Label("Đặc Quyền Bản Native iOS SVIP+", systemImage: "sparkles")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(VipTheme.textMain)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                featureTile(icon: "square.grid.2x2.fill", color: VipTheme.royalBlue, title: "Đa Giả Lập SVIP", desc: "Xem lưới & đồng bộ thao tác không giới hạn tab")
                featureTile(icon: "gamecontroller.fill", color: VipTheme.indigo, title: "Tay Cầm Haptic", desc: "Rung phản hồi xúc giác & tự độ vị trí phím")
                featureTile(icon: "repeat.circle.fill", color: VipTheme.emerald, title: "Macro & AutoClick", desc: "Treo game AFK 24/7 điều khiển ngay từ iPhone")
                featureTile(icon: "eye.slash.fill", color: VipTheme.amberGold, title: "Che Màn Hình Chủ", desc: "Tắt đen màn vật lý ở PC chống người lạ nhìn")
            }
        }
    }

    private func featureTile(icon: String, color: Color, title: String, desc: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.12))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(color)
            }
            Text(title)
                .font(.system(size: 13.5, weight: .bold))
                .foregroundColor(VipTheme.textMain)
            Text(desc)
                .font(.system(size: 11.5))
                .foregroundColor(VipTheme.textSub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .vipCard(padding: 14)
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

// MARK: - RemoteSessionView

struct RemoteSessionView: View {
    @ObservedObject var client: OmniLinkClient

    enum ActiveSheet: Identifiable {
        case multiGrid, quality, keyboard, macro, files
        var id: Int { hashValue }
    }

    @State private var activeSheet: ActiveSheet? = nil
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
                            .background(Color.white.opacity(0.96))
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(VipTheme.royalBlue.opacity(0.45), lineWidth: 1))
                            .shadow(color: Color.black.opacity(0.18), radius: 10, x: 0, y: 4)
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
                                handlePointerChanged(val.location, start: val.startLocation, frameSize: fitted.size)
                            }
                            .onEnded { val in
                                handlePointerEnded(val.location, frameSize: fitted.size)
                            }
                    )
                    .simultaneousGesture(
                        MagnificationGesture()
                            .onChanged { val in
                                zoomScale = max(1.0, min(3.5, lastZoom * val))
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
                    ProgressView()
                        .scaleEffect(1.3)
                        .tint(.white)
                    Text("Đang đồng bộ khung hình 60FPS...")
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

    private func handlePointerChanged(_ loc: CGPoint, start: CGPoint, frameSize: CGSize) {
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

    private var topFloatingHud: some View {
        HStack(spacing: 8) {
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
                Divider().frame(height: 14)

                Text("\(client.telemetry.pingMs) ms")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(VipTheme.royalBlue)

                Text("CPU \(client.telemetry.cpu)%")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundColor(VipTheme.textSub)

                if client.telemetry.syncCount > 0 {
                    Text("SYNC \(client.telemetry.syncCount)")
                        .font(.system(size: 10.5, weight: .black))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(VipTheme.indigo)
                        .clipShape(Capsule())
                }

                Spacer(minLength: 4)

                Button {
                    VipHaptics.light()
                    client.refreshSources()
                    gridThumbTick += 1
                    activeSheet = .multiGrid
                } label: {
                    Label("Đa Cửa Sổ", systemImage: "square.grid.2x2.fill")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(VipTheme.royalBlue)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(VipTheme.royalBlue.opacity(0.12))
                        .clipShape(Capsule())
                }

                Button {
                    isLandscape.toggle()
                    OrientationController.rotate(to: isLandscape ? .landscapeRight : .portrait)
                } label: {
                    Image(systemName: "rotate.right.fill")
                        .font(.system(size: 13, weight: .bold))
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
                        .font(.system(size: 12.5, weight: .bold))
                        .foregroundColor(.white)
                        .padding(6)
                        .background(VipTheme.rose)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(Color.white.opacity(0.93))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(VipTheme.border, lineWidth: 1))
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 3)
    }

    private var bottomFloatingDock: some View {
        HStack(spacing: 6) {
            dockButton(icon: "slider.horizontal.3", title: "Chất lượng", active: false) {
                client.refreshSources()
                activeSheet = .quality
            }
            dockButton(icon: "gamecontroller.fill", title: "Tay cầm", active: showGamepad) {
                showGamepad.toggle()
            }
            dockButton(icon: "keyboard.fill", title: "Phím/Gõ", active: false) {
                activeSheet = .keyboard
            }
            dockButton(icon: "bolt.badge.automatic.fill", title: "Macro/AFK", active: client.telemetry.autoClickOn || client.telemetry.macroRunning) {
                activeSheet = .macro
            }
            dockButton(icon: "folder.fill.badge.gearshape", title: "File/Bảo mật", active: client.telemetry.privacyOn) {
                client.fetchSharedFiles()
                activeSheet = .files
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(VipTheme.border, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.18), radius: 12, x: 0, y: 4)
    }

    private func dockButton(icon: String, title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            VipHaptics.light()
            action()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 15, weight: .bold))
                Text(title)
                    .font(.system(size: 10, weight: .bold))
                    .lineLimit(1)
            }
            .foregroundColor(active ? .white : VipTheme.textMain)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(active ? AnyShapeStyle(VipTheme.primaryBtnGradient) : AnyShapeStyle(Color.clear))
            .clipShape(RoundedRectangle(cornerRadius: 13, style: .continuous))
        }
    }

    private func gamepadOverlay(in size: CGSize) -> some View {
        ZStack {
            VStack {
                HStack(spacing: 8) {
                    Text("Tay Cầm VIP")
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(VipTheme.textMain)
                    Button(editGamepad ? "Lưu vị trí" : "Sửa nút") {
                        editGamepad.toggle()
                        client.saveGamepad()
                    }
                    .font(.system(size: 11.5, weight: .bold))
                    .foregroundColor(editGamepad ? .white : VipTheme.royalBlue)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(editGamepad ? VipTheme.amberGold : VipTheme.royalBlue.opacity(0.12))
                    .clipShape(Capsule())

                    Button("+ Phím") { showAddKeyAlert = true }
                        .font(.system(size: 11.5, weight: .bold))
                        .foregroundColor(VipTheme.indigo)

                    Button("Mặc định") {
                        client.gamepadButtons = GamepadButtonModel.defaultLayout
                        client.saveGamepad()
                    }
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(VipTheme.textSub)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.92))
                .clipShape(Capsule())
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
                            Label("Xếp Ô Lưới Đều Trên PC", systemImage: "rectangle.grid.2x2.fill")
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
                                        Text(synced ? "✓ Đang Đồng Bộ" : "Đồng Bộ")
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

                Section(header: Text("TỐC ĐỘ KHUNG HÌNH & ĐỘ NÉT SVIP+")) {
                    Picker("FPS", selection: $client.targetFps) {
                        Text("60 FPS Ultra").tag(60)
                        Text("45 FPS Mượt").tag(45)
                        Text("30 FPS 4G").tag(30)
                        Text("15 FPS AFK").tag(15)
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: client.targetFps) { _ in client.applyStreamConfig() }

                    Picker("Độ phân giải", selection: $client.scalePercent) {
                        Text("100% Gốc").tag(100)
                        Text("75% HD+").tag(75)
                        Text("55% Nhẹ").tag(55)
                        Text("40% Siêu nhẹ").tag(40)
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

                Section(header: Text("CHẾ ĐỘ ĐIỀU KHIỂN CẢM ỨNG")) {
                    Picker("Kiểu chạm", selection: $touchMode) {
                        Text("Chạm Trực Tiếp (Giả lập / Game)").tag("direct")
                        Text("Bàn Di Chuột Trackpad (Desktop)").tag("trackpad")
                    }
                    if zoomScale != 1.0 {
                        Button("Đặt lại thu phóng 100%") {
                            zoomScale = 1.0
                            lastZoom = 1.0
                        }
                    }
                }
            }
            .navigationTitle("Chất Lượng 60FPS")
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
                        ("Alt+Tab", { client.sendCombo([18, 9]) }),
                        ("Win+D", { client.sendCombo([91, 68]) }),
                        ("Ctrl+C", { client.sendCombo([17, 67]) }),
                        ("Ctrl+V", { client.sendCombo([17, 86]) }),
                        ("Ctrl+A", { client.sendCombo([17, 65]) }),
                        ("Ctrl+Z", { client.sendCombo([17, 90]) }),
                        ("Alt+F4", { client.sendCombo([18, 115]) }),
                        ("▲ Lên", { client.sendKey(vk: 38) }),
                        ("▼ Xuống", { client.sendKey(vk: 40) }),
                        ("◄ Trái", { client.sendKey(vk: 37) }),
                        ("► Phải", { client.sendKey(vk: 39) }),
                        ("Chuột Phải", { client.sendMouse(act: "click", x: 0.5, y: 0.5, btn: "right") }),
                        ("🔉 Giảm", { client.sendPower("vol_down") }),
                        ("🔊 Tăng", { client.sendPower("vol_up") }),
                        ("🔇 Tắt âm", { client.sendPower("vol_mute") })
                    ]

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 82), spacing: 8)], spacing: 8) {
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
            .navigationTitle("Bàn Phím & Phím Tắt PC")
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

                        Button("Dừng") {
                            client.stopMacro()
                        }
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
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Che Màn Hình Chủ (Privacy Mode)")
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
                            Button("Đọc từ PC sang iPhone") {
                                client.pullClipboard()
                            }
                            .font(.system(size: 12.5, weight: .bold))
                            .foregroundColor(VipTheme.royalBlue)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(VipTheme.royalBlue.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 9))

                            Button("Dán từ iPhone lên PC") {
                                client.pushClipboard("")
                            }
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
                            Button {
                                showFileImporter = true
                            } label: {
                                Label("Tải File Lên PC", systemImage: "arrow.up.doc.fill")
                                    .font(.system(size: 12.5, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(VipTheme.primaryBtnGradient)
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
                                        Button("Cài APK") {
                                            client.installApkOnHost(name: f.name)
                                        }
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

                    HStack(spacing: 8) {
                        Button("🔒 Khóa Win") { client.sendPower("lock") }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VipTheme.textMain)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                            .overlay(RoundedRectangle(cornerRadius: 9).stroke(VipTheme.border))

                        Button("⏲ Hẹn Tắt 15p") { client.sendPower("shutdown_15m") }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VipTheme.rose)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(VipTheme.rose.opacity(0.1))
                            .clipShape(RoundedRectangle(cornerRadius: 9))

                        Button("Hủy Tắt") { client.sendPower("shutdown_cancel") }
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(VipTheme.textSub)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.white)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                            .overlay(RoundedRectangle(cornerRadius: 9).stroke(VipTheme.border))
                    }
                }
                .padding(16)
            }
            .background(VipTheme.canvas)
            .navigationTitle("File, APK & Bảo Mật PC")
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
            .font(.system(size: 12, weight: .heavy))
            .foregroundColor(isEditing ? VipTheme.textMain : .white)
            .frame(width: 54, height: 54)
            .background(
                Circle()
                    .fill(isEditing
                          ? VipTheme.amberGold.opacity(0.88)
                          : (isPressed ? VipTheme.royalBlue.opacity(0.78) : Color.black.opacity(0.45)))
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
