//
//  ContentView.swift
//  RoastForge
//
//  Complete implementation with themes, credits, and in-app purchases
//

import SwiftUI
import PhotosUI
import Combine
import StoreKit
import UIKit

// MARK: - Root with Tabs
struct RootView: View {
    @StateObject private var store = RoastStore()
    @StateObject private var premiumManager = PremiumManager.shared
    @State private var navigateToStore = false

    var body: some View {
        TabView {
            CreateRoastScreen()
                .environmentObject(store)
                .environmentObject(premiumManager)
                .tabItem { Label("Create", systemImage: "flame") }

            HistoryScreen()
                .environmentObject(store)
                .tabItem { Label("History", systemImage: "clock") }
            
            StoreScreen()
                .environmentObject(premiumManager)
                .tabItem { Label("Store", systemImage: "cart") }

            AboutScreen()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            premiumManager.loadProducts()
        }
    }
}

// MARK: - Enhanced Models
struct RoastItem: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    let text: String
    let intensity: RoastIntensity
    let style: RoastStyle
    let categories: [RoastCategory]
    let theme: RoastTheme
    let imageJPEGData: Data?
}

enum RoastIntensity: String, CaseIterable, Codable, Hashable {
    case medium, high, extreme
    var emoji: String { switch self { case .medium: return "😊"; case .high: return "🔥"; case .extreme: return "💀" } }
    var title: String { rawValue.capitalized }
    var promptModifier: String {
        switch self {
        case .medium: return "Keep it light and playful."
        case .high: return "Go harder but keep it funny and non-harmful."
        case .extreme: return "Turn up the heat with savage humor, but avoid slurs, hate, or harassment."
        }
    }
}

enum RoastStyle: String, CaseIterable, Codable, Hashable {
    case oneLiner = "One‑liner"
    case caption = "Meme caption"
    case paragraph = "Paragraph"
}

enum RoastCategory: String, CaseIterable, Codable, Hashable {
    case looks, hobbies, habits, random
    var title: String { rawValue.capitalized }
}

enum RoastTheme: String, CaseIterable, Codable, Hashable {
    // Free themes
    case classic = "Classic"
    case random = "Random"
    
    // Premium themes
    case valentine = "Valentine's Day"
    case birthday = "Birthday Bash"
    case graduation = "Graduation"
    case halloween = "Halloween"
    case christmas = "Christmas"
    case newYear = "New Year"
    case summer = "Summer Vibes"
    case workplace = "Office Roast"
    case sports = "Sports Fan"
    case gaming = "Gaming"
    case fashion = "Fashion Police"
    case cooking = "Gordon Ramsay"
    case dating = "Dating Profile"
    case social = "Social Media"
    case boomer = "OK Boomer"
    case genZ = "Gen Z Slang"
    
    var emoji: String {
        switch self {
        case .classic: return "🔥"
        case .random: return "🎲"
        case .valentine: return "💕"
        case .birthday: return "🎂"
        case .graduation: return "🎓"
        case .halloween: return "🎃"
        case .christmas: return "🎄"
        case .newYear: return "🎊"
        case .summer: return "☀️"
        case .workplace: return "💼"
        case .sports: return "⚽"
        case .gaming: return "🎮"
        case .fashion: return "👗"
        case .cooking: return "👨‍🍳"
        case .dating: return "📱"
        case .social: return "📸"
        case .boomer: return "👴"
        case .genZ: return "💀"
        }
    }
    
    var description: String {
        switch self {
        case .classic: return "Timeless burns"
        case .random: return "Surprise me!"
        case .valentine: return "Love hurts... literally"
        case .birthday: return "Another year older, another year to roast"
        case .graduation: return "Smart enough to graduate, dumb enough for this"
        case .halloween: return "Scary roasts for spooky season"
        case .christmas: return "Ho ho ho-ly brutal"
        case .newYear: return "New year, same roastable you"
        case .summer: return "Hot takes for hot days"
        case .workplace: return "Professional burns"
        case .sports: return "Athletic roasts"
        case .gaming: return "Noob-level destruction"
        case .fashion: return "Style crimes exposed"
        case .cooking: return "This roast is RAW!"
        case .dating: return "Swipe left on dignity"
        case .social: return "Influencer reality check"
        case .boomer: return "Back in my day..."
        case .genZ: return "No cap, fr fr"
        }
    }
    
    var isPremium: Bool {
        switch self {
        case .classic, .random:
            return false
        default:
            return true
        }
    }
    
    var promptModifier: String {
        switch self {
        case .classic: return "Use classic roasting style with timeless humor."
        case .random: return "Mix different styles randomly."
        case .valentine: return "Use romantic/dating references, love gone wrong, Valentine's Day themes."
        case .birthday: return "Reference getting older, birthday parties, aging, milestones."
        case .graduation: return "Academic jokes, student life, future prospects, education themes."
        case .halloween: return "Spooky, horror movie references, costume jokes, scary themes."
        case .christmas: return "Holiday references, gift-giving, family gatherings, festive themes."
        case .newYear: return "Resolutions, fresh starts, calendar jokes, time passing."
        case .summer: return "Beach, vacation, hot weather, summer activities themes."
        case .workplace: return "Office humor, professional life, career jokes, work references."
        case .sports: return "Athletic references, team sports, fitness, competition themes."
        case .gaming: return "Video game references, gamer culture, online gaming, tech jokes."
        case .fashion: return "Style choices, fashion trends, outfit criticism, appearance."
        case .cooking: return "Use Gordon Ramsay style, kitchen disasters, food references."
        case .dating: return "Dating app culture, modern romance, relationship status jokes."
        case .social: return "Instagram, TikTok, social media addiction, influencer culture."
        case .boomer: return "Use older generation humor, 'back in my day' style, traditional values."
        case .genZ: return "Use Gen Z slang: 'no cap', 'fr', 'slay', 'periodt', modern internet culture."
        }
    }
    
    var isSeasonallyAvailable: Bool {
        let now = Date()
        let calendar = Calendar.current
        let month = calendar.component(.month, from: now)
        
        switch self {
        case .valentine: return month == 2 || month == 1
        case .graduation: return month >= 5 && month <= 6
        case .halloween: return month == 10
        case .christmas: return month == 12 || month == 1
        case .newYear: return month == 1 || month == 12
        case .summer: return month >= 6 && month <= 8
        default: return true
        }
    }
}

// MARK: - Premium Manager with StoreKit
@MainActor
class PremiumManager: NSObject, ObservableObject {
    static let shared = PremiumManager()
    static let maxFreeCreditsPerDay = 3
    
    @Published var products: [Product] = []
    @Published var purchasedProducts: Set<String> = []
    @Published var credits: Int = 0
    @Published var freeCreditsRemaining: Int = 3
    @Published var hasPremiumThemes: Bool = false
    @Published var isLoading = false
    
    private let productIDs: Set<String> = [
        "roastforge.credits.10",
        "roastforge.credits.30",
        "roastforge.credits.60",
        "roastforge.themes.premium",
        "roastforge.subscription.monthly"
    ]
    
    override init() {
        super.init()
        loadUserData()
        Task {
            await requestProducts()
            await updateCustomerProductStatus()
        }
        // Start listening for transaction updates at app launch
        Task.detached { [weak self] in
            for await result in Transaction.updates {
                guard let self = self else { return }
                do {
                    let transaction = try await Self.checkVerified(result)
                    await MainActor.run {
                        self.updatePurchaseStatus(for: transaction.productID, purchased: true)
                    }
                    await transaction.finish()
                } catch {
                    print("Transaction update verification failed: \(error)")
                }
            }
        }
    }
    
    func loadProducts() {
        Task {
            await requestProducts()
        }
    }
    
    private func requestProducts() async {
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            print("Failed to load products: \(error)")
        }
    }
    
    private func updateCustomerProductStatus() async {
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try Self.checkVerified(result)
                updatePurchaseStatus(for: transaction.productID, purchased: true)
            } catch {
                print("Transaction verification failed: \(error)")
            }
        }
    }
    
    private static func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
    
    private func updatePurchaseStatus(for productID: String, purchased: Bool) {
        if purchased {
            purchasedProducts.insert(productID)
        } else {
            purchasedProducts.remove(productID)
        }
        
        // Update specific features based on product
        switch productID {
        case "roastforge.themes.premium":
            hasPremiumThemes = purchased
        case "roastforge.subscription.monthly":
            hasPremiumThemes = purchased
        case "roastforge.credits.10":
            if purchased { addCredits(10) }
        case "roastforge.credits.30":
            if purchased { addCredits(30) }
        case "roastforge.credits.60":
            if purchased { addCredits(60) }
        default:
            break
        }
        
        saveUserData()
    }
    
    func purchase(_ product: Product) async throws {
        isLoading = true
        defer { isLoading = false }
        
        let result = try await product.purchase()
        
        switch result {
        case .success(let verification):
            let transaction = try Self.checkVerified(verification)
            updatePurchaseStatus(for: transaction.productID, purchased: true)
            await transaction.finish()
            
        case .userCancelled, .pending:
            break
        default:
            break
        }
    }
    
    func canUseTheme(_ theme: RoastTheme) -> Bool {
        return !theme.isPremium || hasPremiumThemes || purchasedProducts.contains("roastforge.subscription.monthly")
    }
    
    func canGenerate() -> Bool {
        return freeCreditsRemaining > 0 || credits > 0 || purchasedProducts.contains("roastforge.subscription.monthly")
    }
    
    func useCredit() {
        if freeCreditsRemaining > 0 {
            freeCreditsRemaining -= 1
        } else if credits > 0 {
            credits -= 1
        }
        saveUserData()
    }
    
    private func addCredits(_ amount: Int) {
        credits += amount
        saveUserData()
    }
    
    func refreshFreeCredits() {
        let lastRefresh = UserDefaults.standard.object(forKey: "lastCreditRefresh") as? Date ?? Date.distantPast
        let now = Date()
        
        if !Calendar.current.isDate(lastRefresh, inSameDayAs: now) {
            freeCreditsRemaining = 3
            UserDefaults.standard.set(now, forKey: "lastCreditRefresh")
            saveUserData()
        }
    }
    
    private func saveUserData() {
        UserDefaults.standard.set(credits, forKey: "credits")
        UserDefaults.standard.set(freeCreditsRemaining, forKey: "freeCredits")
        UserDefaults.standard.set(hasPremiumThemes, forKey: "hasPremiumThemes")
        UserDefaults.standard.set(Array(purchasedProducts), forKey: "purchasedProducts")
    }
    
    private func loadUserData() {
        credits = UserDefaults.standard.integer(forKey: "credits")
        freeCreditsRemaining = UserDefaults.standard.integer(forKey: "freeCredits")
        if freeCreditsRemaining == 0 { freeCreditsRemaining = 3 }
        hasPremiumThemes = UserDefaults.standard.bool(forKey: "hasPremiumThemes")
        let purchasedArray = UserDefaults.standard.array(forKey: "purchasedProducts") as? [String] ?? []
        purchasedProducts = Set(purchasedArray)
        
        refreshFreeCredits()
    }
    
    // Add receipt validation for security
    func validateReceipt() async {
        guard let receiptURL = Bundle.main.appStoreReceiptURL,
              FileManager.default.fileExists(atPath: receiptURL.path) else {
            print("No receipt found")
            return
        }
        
        // In production, validate receipt with your server
        // This prevents piracy and ensures legitimate purchases
        await updateCustomerProductStatus()
    }
    
    // Restore purchases functionality
    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await AppStore.sync()
            await updateCustomerProductStatus()
        } catch {
            print("Failed to restore purchases: \(error)")
        }
    }
    
    // Check subscription status
    func checkSubscriptionStatus() async {
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try Self.checkVerified(result)
                if transaction.productID == "roastforge.subscription.monthly" {
                    // Check if subscription is active
                    if let expirationDate = transaction.expirationDate,
                       expirationDate > Date() {
                        await MainActor.run {
                            self.hasPremiumThemes = true
                        }
                    }
                }
            } catch {
                print("Failed to verify subscription: \(error)")
            }
        }
    }
}

enum StoreError: Error {
    case failedVerification
}

// MARK: - Store (History + Streaks)
final class RoastStore: ObservableObject {
    @Published var history: [RoastItem] = [] { didSet { persist() } }
    @Published var streakCount: Int = 0
    @Published var lastRoastDay: String = ""

    private let historyKey = "roast.history"
    private let streakKey = "roast.streak"
    private let dateKey = "roast.lastDay"

    init() { load() }

    func add(_ item: RoastItem) {
        history.insert(item, at: 0)
        updateStreak()
    }

    private func updateStreak() {
        let day = Self.dayString(Date())
        if day == lastRoastDay { return }
        if let last = ISO8601DateFormatter().date(from: lastRoastDay), Calendar.current.isDateInYesterday(last) {
            streakCount += 1
        } else if lastRoastDay.isEmpty { streakCount = 1 }
        else { streakCount = 1 }
        lastRoastDay = day
        UserDefaults.standard.set(streakCount, forKey: streakKey)
        UserDefaults.standard.set(lastRoastDay, forKey: dateKey)
    }

    static func dayString(_ date: Date) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withFullDate]
        return f.string(from: date)
    }

    private func persist() {
        do { let data = try JSONEncoder().encode(history)
            UserDefaults.standard.set(data, forKey: historyKey)
        } catch { print("Persist error: \(error)") }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: historyKey),
           let list = try? JSONDecoder().decode([RoastItem].self, from: data) {
            history = list
        }
        streakCount = UserDefaults.standard.integer(forKey: streakKey)
        lastRoastDay = UserDefaults.standard.string(forKey: dateKey) ?? ""
    }
}

// MARK: - Create Screen
struct CreateRoastScreen: View {
    @EnvironmentObject var store: RoastStore
    @EnvironmentObject var premiumManager: PremiumManager
    @State private var selectedUIImage: UIImage?
    @State private var showPicker = false
    @State private var showCamera = false
    @State private var friendHint: String = ""
    @State private var intensity: RoastIntensity = .high
    @State private var style: RoastStyle = .caption
    @State private var categories: Set<RoastCategory> = [.random]
    @State private var selectedTheme: RoastTheme = .classic
    @State private var count: Int = 1
    @State private var outputs: [String] = []
    @State private var loading = false
    @State private var errorMessage: String?
    @State private var showShare = false
    @State private var showExtremeWarning = false
    @State private var showThemeLockedAlert = false
    @State private var showCreditsAlert = false
    @State private var navigateToStore = false
    @State private var showResultOverlay = false

    @State private var copySuccessIndex: Int? = nil

    var body: some View {
        NavigationView {
            ZStack {
                AnimatedFireBackground()
                ScrollView {
                    VStack(spacing: 18) {
                        header
                        creditsDisplay
                        imagePicker
                        themeSelection
                        intensityRow
                        settings
                        actionButton
                    }
                    .padding(16)
                }
            }
            .navigationBarHidden(true)
            .overlay(
                Group {
                    if loading {
                        ZStack {
                            Color.black.opacity(0.7).ignoresSafeArea()
                            VStack(spacing: 24) {
                                Text("🔥 Forging your roast...")
                                    .font(.title.bold())
                                    .foregroundColor(.orange)
                                    .shadow(color: .orange, radius: 10)
                                    .transition(.move(edge: .top))
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .orange))
                                    .scaleEffect(1.8)
                                Text("Summoning devastating burns...")
                                    .font(.headline)
                                    .foregroundColor(.white.opacity(0.85))
                                    .transition(.move(edge: .bottom))
                            }
                            .padding(32)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 32))
                            .shadow(radius: 24)
                        }
                        .transition(.opacity)
                        .zIndex(100)
                    }
                }
            )
        }
        .sheet(isPresented: $showPicker) { PhotoPicker(image: $selectedUIImage) }
        .sheet(isPresented: $showCamera) { CameraPicker(image: $selectedUIImage) }
        .sheet(isPresented: $navigateToStore) {
            StoreScreen().environmentObject(premiumManager)
        }
        .fullScreenCover(isPresented: $showResultOverlay) {
            RoastResultOverlayMulti(
                image: selectedUIImage,
                roasts: outputs,
                intensity: intensity,
                style: style,
                categories: Array(categories),
                theme: selectedTheme,
                hint: friendHint,
                onClose: {
                    showResultOverlay = false
                    outputs = []
                    copySuccessIndex = nil
                },
                onSave: { index in saveToHistory(index: index) }
            )
            .environmentObject(store)
            .environmentObject(premiumManager)
        }
        .alert("🔒 Premium Theme", isPresented: $showThemeLockedAlert) {
            Button("Unlock Themes") { navigateToStore = true }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Unlock \(selectedTheme.rawValue) and all premium themes!")
        }
        .alert("⚠️ Extreme Roasting Warning", isPresented: $showExtremeWarning) {
            Button("Cancel", role: .cancel) { intensity = .high }
            Button("I'm Ready", role: .destructive) { /* intensity already set */ }
        } message: {
            Text("You've selected EXTREME mode! This will produce savage, no-holds-barred roasts. Make sure you and your friends can handle the heat! 🔥💀")
        }
        .alert("No Credits Remaining", isPresented: $showCreditsAlert) {
            Button("Get Credits") { navigateToStore = true }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("You've used all your free roasts today! Get more credits to keep roasting.")
        }
        .onAppear {
            premiumManager.refreshFreeCredits()
        }
        .toolbar { ToolbarItem(placement: .navigationBarTrailing) { StreakPill(count: store.streakCount) } }
    }

    var header: some View {
        VStack(spacing: 6) {
            Text("Create Roast")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom))
            Text("Upload a photo, pick the burn level, and let the flames begin.")
                .font(.subheadline).foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    var creditsDisplay: some View {
        HStack(spacing: 18) {
            // Free credits flame (daily quota)
            if premiumManager.freeCreditsRemaining >= 0 {
                VStack(spacing: 2) {
                    RoastTokenFlame(
                        currentTokens: premiumManager.freeCreditsRemaining,
                        maxTokens: PremiumManager.maxFreeCreditsPerDay
                    )
                    Text("Free")
                        .font(.caption2).foregroundColor(.green)
                }
            }
            // Paid credits flame (purchased)
            if premiumManager.credits > 0 {
                VStack(spacing: 2) {
                    // For maxTokens, use 60 as a reasonable visual scale (update if your max purchase is different)
                    RoastTokenFlame(
                        currentTokens: premiumManager.credits,
                        maxTokens: 60
                    )
                    Text("Paid")
                        .font(.caption2).foregroundColor(.orange)
                }
            }
            Spacer()
            NavigationLink(destination: StoreScreen().environmentObject(premiumManager)) {
                Text("Get More")
                    .font(.caption.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(.orange.gradient)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    var imagePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let ui = selectedUIImage {
                ZStack(alignment: .bottomLeading) {
                    Image(uiImage: ui)
                        .resizable().scaledToFill()
                        .frame(height: 280)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.orange, lineWidth: 2))
                    
                    VStack {
                        HStack {
                            Spacer()
                            Button(action: { selectedUIImage = nil }) {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.white, .black.opacity(0.8))
                                    .background(Circle().fill(.black.opacity(0.5)))
                            }
                            .padding(12)
                        }
                        Spacer()
                    }
                    
                    GlassBar(icon: "bolt.circle.fill", title: "Ready to roast!", subtitle: "Let's do this!")
                        .padding(12)
                }
            } else {
                RoundedRectangle(cornerRadius: 20)
                    .fill(.white.opacity(0.06))
                    .frame(height: 220)
                    .overlay(
                        VStack(spacing: 10) {
                            Image(systemName: "photo.on.rectangle.angled").font(.system(size: 44))
                            Text("Add a friend's photo")
                                .font(.headline)
                            Text("Use gallery or camera")
                                .font(.caption).foregroundColor(.white.opacity(0.6))
                            HStack {
                                Button { showPicker = true } label: {
                                    Label("Gallery", systemImage: "photo")
                                }
                                .buttonStyle(FlameButtonStyle(tint: .orange))
                                Button { showCamera = true } label: {
                                    Label("Camera", systemImage: "camera")
                                }
                                .buttonStyle(FlameButtonStyle(tint: .red))
                            }
                            .padding(.top, 4)
                        }
                    )
            }
            TextField("Optional hint (e.g. loves Fortnite, tiny car)", text: $friendHint)
                .textFieldStyle(.roundedBorder)
                .font(.callout)
        }
    }
    
    var themeSelection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("🎭 Roast Theme")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(RoastTheme.allCases.filter { $0.isSeasonallyAvailable }, id: \.self) { theme in
                        ThemeCard(
                            theme: theme,
                            isSelected: selectedTheme == theme,
                            canUse: premiumManager.canUseTheme(theme)
                        ) {
                            selectTheme(theme)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.horizontal, -16)
        }
    }

    var intensityRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Burn Level").font(.headline)
            HStack(spacing: 10) {
                ForEach(RoastIntensity.allCases, id: \.self) { lvl in
                    Button {
                        withAnimation(.spring()) {
                            if lvl == .extreme {
                                intensity = lvl
                                showExtremeWarning = true
                            } else {
                                intensity = lvl
                            }
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(lvl.emoji).font(.system(size: 26))
                            Text(lvl.title).font(.caption)
                        }
                        .padding(.vertical, 12)
                        .frame(maxWidth: .infinity)
                        .background(intensity == lvl ? .orange.opacity(0.9) : .white.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
            }
        }
    }

    var settings: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 14) {
                Picker("Style", selection: $style) {
                    ForEach(RoastStyle.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)

                VStack(alignment: .leading) {
                    Text("Focus").font(.subheadline).foregroundColor(.white.opacity(0.8))
                    FlowWrap(RoastCategory.allCases, id: \.self) { cat in
                        SelectChip(title: cat.title, selected: categories.contains(cat)) {
                            if categories.contains(cat) { categories.remove(cat) } else { categories.insert(cat) }
                        }
                    }
                }

                Stepper(value: $count, in: 1...3) {
                    Text("Number of roasts: \(count)")
                }
            }
            .padding(.top, 8)
        } label: {
            HStack { Image(systemName: "target"); Text("Roast Settings") }
                .font(.headline)
                .padding(12)
                .frame(maxWidth: .infinity)
                .background(.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    var actionButton: some View {
        Button(action: generateRoast) {
            HStack {
                Image(systemName: "flame.fill")
                Text("ROAST ME TO OBLIVION!").bold()
                Image(systemName: "flame.fill")
            }
            .font(.headline)
            .padding()
            .frame(maxWidth: .infinity)
            .background(premiumManager.canGenerate() ?
                       LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing) :
                       LinearGradient(colors: [.gray, .gray.opacity(0.8)], startPoint: .leading, endPoint: .trailing))
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .orange.opacity(0.6), radius: 12, x: 0, y: 6)
            .padding(.bottom, 40)
        }
        .buttonStyle(.plain)
        .disabled(!premiumManager.canGenerate())
    }

    // MARK: Actions
    private func selectTheme(_ theme: RoastTheme) {
        if premiumManager.canUseTheme(theme) {
            selectedTheme = theme
        } else {
            showThemeLockedAlert = true
        }
    }
    
    func generateRoast() {
        guard premiumManager.canGenerate() else {
            showCreditsAlert = true
            return
        }
        
        loading = true
        outputs = []
        errorMessage = nil
        
        // Use a single credit for 5 roasts, or modify as desired
        premiumManager.useCredit()
        
        let cats = categories.isEmpty ? [RoastCategory.random] : Array(categories)
        
        let imageData = selectedUIImage?.jpegData(compressionQuality: 0.8)
        
        Task {
            do {
                // We will generate 5 roasts parallelly
                var generatedRoasts: [String] = []
                try await withThrowingTaskGroup(of: String.self) { group in
                    for _ in 0..<5 {
                        group.addTask {
                            let prompt = BuildPrompt.make(intensity: intensity, style: style, categories: cats, theme: selectedTheme, hint: friendHint)
                            return try await OpenAIService.shared.generateRoast(prompt: prompt, imageData: imageData)
                        }
                    }
                    for try await roast in group {
                        generatedRoasts.append(roast.trimmingCharacters(in: .whitespacesAndNewlines))
                    }
                }
                
                await MainActor.run {
                    withAnimation {
                        outputs = generatedRoasts
                        loading = false
                        showResultOverlay = true
                    }
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    loading = false
                }
            }
        }
    }

    func saveToHistory(index: Int) {
        guard outputs.indices.contains(index) else { return }
        let item = RoastItem(id: UUID(), date: Date(), text: outputs[index], intensity: intensity, style: style, categories: Array(categories), theme: selectedTheme, imageJPEGData: selectedUIImage?.jpegData(compressionQuality: 0.85))
        store.add(item)
    }
}



// MARK: - Roast Result Overlay for Multiple Roasts with Copy
struct RoastResultOverlayMulti: View {
    @EnvironmentObject var store: RoastStore
    @EnvironmentObject var premiumManager: PremiumManager
    
    let image: UIImage?
    let roasts: [String]
    let intensity: RoastIntensity
    let style: RoastStyle
    let categories: [RoastCategory]
    let theme: RoastTheme
    let hint: String
    
    let onClose: () -> Void
    let onSave: (Int) -> Void
    
    @State private var copySuccessIndex: Int? = nil
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("🔥 Your Roasts")
                    .font(.title3.bold())
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                if let ui = image {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(radius: 6)
                        .padding(.bottom, 6)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Theme:").bold()
                        Text("\(theme.emoji) \(theme.rawValue)")
                    }
                    if !hint.isEmpty {
                        HStack {
                            Text("Hint:").bold()
                            Text(hint)
                        }
                    }
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(roasts.indices, id: \.self) { idx in
                            roastCard(index: idx)
                        }
                    }
                    .padding(.horizontal, 12)
                }
                
                Spacer()
            }
            .padding(16)
            .background(
                LinearGradient(colors: [.black.opacity(0.85), .black.opacity(0.95)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        onClose()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    @ViewBuilder
    func roastCard(index: Int) -> some View {
        let text = roasts[index]
        VStack(alignment: .leading, spacing: 6) {
            Text(text)
                .font(.callout)
                .foregroundColor(.white)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack(spacing: 12) {
                Button(action: {
                    UIPasteboard.general.string = text
                    withAnimation {
                        copySuccessIndex = index
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            if copySuccessIndex == index {
                                copySuccessIndex = nil
                            }
                        }
                    }
                }) {
                    Label(copySuccessIndex == index ? "Copied!" : "Copy", systemImage: copySuccessIndex == index ? "checkmark.circle.fill" : "doc.on.doc")
                        .foregroundColor(copySuccessIndex == index ? .green : .orange)
                }
                .buttonStyle(PlainButtonStyle())
                
                Button(action: {
                    onSave(index)
                }) {
                    Label("Save", systemImage: "tray.and.arrow.down")
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                
                Spacer()
            }
            .font(.caption)
        }
        .padding(12)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 6)
    }
}



// MARK: - Roast Result Overlay (Deprecated, kept for reference)
/*
struct RoastResultOverlay: View {
    @EnvironmentObject var store: RoastStore
    @EnvironmentObject var premiumManager: PremiumManager
    
    let image: UIImage?
    let text: String
    let intensity: RoastIntensity
    let style: RoastStyle
    let categories: [RoastCategory]
    let theme: RoastTheme
    
    let onClose: () -> Void
    let onSave: () -> Void
    let onShare: () -> Void
    let onRoulette: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 12) {
                Text("🔥 Your Roast")
                    .font(.title3.bold())
                    .padding(.top, 8)
                
                MemeCard(image: image, text: text)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(radius: 8)
                
                HStack {
                    Button { onShare() } label: {
                        Label("Share", systemImage: "square.and.arrow.up")
                    }
                    .buttonStyle(FlameButtonStyle(tint: .orange))
                    
                    Button { onSave() } label: {
                        Label("Save", systemImage: "tray.and.arrow.down")
                    }
                    .buttonStyle(FlameButtonStyle(tint: .red))
                    
                    Button { onRoulette() } label: {
                        Label("Roulette", systemImage: "shuffle")
                    }
                    .buttonStyle(FlameButtonStyle(tint: .pink))
                    
                    Spacer()
                }
                .padding(.top, 6)
                
                Spacer()
            }
            .padding(16)
            .background(
                LinearGradient(colors: [.black.opacity(0.85), .black.opacity(0.95)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        onClose()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
*/

// MARK: - Theme Card Component
struct ThemeCard: View {
    let theme: RoastTheme
    let isSelected: Bool
    let canUse: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? .orange.opacity(0.9) : .white.opacity(0.08))
                        .frame(width: 120, height: 80)
                    
                    VStack(spacing: 4) {
                        Text(theme.emoji)
                            .font(.system(size: 28))
                        
                        if !canUse {
                            Image(systemName: "lock.fill")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                    
                    // Seasonal badge
                    if !theme.isSeasonallyAvailable {
                        VStack {
                            HStack {
                                Spacer()
                                Image(systemName: "clock.fill")
                                    .font(.caption2)
                                    .foregroundColor(.yellow)
                                    .padding(4)
                                    .background(Circle().fill(.black.opacity(0.6)))
                            }
                            Spacer()
                        }
                    }
                }
                
                VStack(spacing: 2) {
                    Text(theme.rawValue)
                        .font(.caption.bold())
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                    
                    Text(theme.description)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(width: 120)
        .opacity(canUse ? 1.0 : 0.6)
    }
}

// MARK: - Store Screen with Complete Purchase Functionality
struct StoreScreen: View {
    @EnvironmentObject var premiumManager: PremiumManager
    @State private var showingPurchaseAlert = false
    @State private var purchaseError: String?
    @State private var isLoading = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    header
                    
                    if premiumManager.products.isEmpty {
                        loadingView
                    } else {
                        creditsSection
                        themesSection
                        subscriptionSection
                        restorePurchasesButton
                    }
                }
                .padding(16)
            }
            .navigationTitle("🔥 RoastForge Store")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                Task {
                    premiumManager.loadProducts()
                }
            }
        }
        .alert("Purchase Error", isPresented: .init(
            get: { purchaseError != nil },
            set: { _ in purchaseError = nil }
        )) {
            Button("OK") { purchaseError = nil }
        } message: {
            if let error = purchaseError {
                Text(error)
            }
        }
        .overlay {
            if isLoading {
                Color.black.opacity(0.3)
                    .ignoresSafeArea()
                ProgressView("Processing...")
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
    
    var header: some View {
        VStack(spacing: 12) {
            Image(systemName: "flame.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom))
            
            Text("Fuel Your Roasting Fire!")
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            
            Text("Get more credits and unlock premium themes to keep the burns coming.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            // Current user status
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Free Credits: \(premiumManager.freeCreditsRemaining)")
                        .font(.caption)
                        .foregroundColor(.green)
                    if premiumManager.credits > 0 {
                        Text("Paid Credits: \(premiumManager.credits)")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                Spacer()
                if premiumManager.hasPremiumThemes {
                    Text("✓ Premium Themes")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
        }
        .padding()
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.2)
            Text("Loading Store...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(minHeight: 200)
    }
    
    var creditsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "bolt.circle.fill")
                    .foregroundColor(.yellow)
                Text("Credits")
                    .font(.title2.bold())
                Spacer()
            }
            
            Text("Each roast costs 1 credit. Get 3 free credits daily!")
                .font(.caption)
                .foregroundColor(.secondary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(creditProducts, id: \.id) { product in
                    CreditProductCard(product: product) {
                        purchaseProduct(product)
                    }
                }
            }
        }
        .padding()
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var themesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "paintpalette.fill")
                    .foregroundColor(.purple)
                Text("Premium Themes")
                    .font(.title2.bold())
                Spacer()
                
                if premiumManager.hasPremiumThemes {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                }
            }
            
            Text("Unlock 15+ premium roast themes for every occasion!")
                .font(.caption)
                .foregroundColor(.secondary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(RoastTheme.allCases.filter { $0.isPremium }, id: \.self) { theme in
                        MiniThemeCard(theme: theme, unlocked: premiumManager.hasPremiumThemes)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.horizontal, -16)
            
            if let themesProduct = themesProduct {
                Button(action: { purchaseProduct(themesProduct) }) {
                    HStack {
                        Image(systemName: premiumManager.hasPremiumThemes ? "checkmark.circle.fill" : "lock.open.fill")
                        Text(premiumManager.hasPremiumThemes ? "✓ Themes Unlocked" : "Unlock All Themes")
                            .bold()
                        Spacer()
                        if !premiumManager.hasPremiumThemes {
                            Text(themesProduct.displayPrice)
                                .bold()
                        }
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: premiumManager.hasPremiumThemes ? [.green, .green.opacity(0.8)] : [.purple, .purple.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .purple.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .buttonStyle(.plain)
                .disabled(premiumManager.hasPremiumThemes || isLoading)
            }
        }
        .padding()
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var subscriptionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "crown.fill")
                    .foregroundColor(.gold)
                Text("RoastForge Pro")
                    .font(.title2.bold())
                Spacer()
                
                Text("BEST VALUE")
                    .font(.caption2.bold())
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        LinearGradient(colors: [.gold, .yellow], startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(Capsule())
            }
            
            VStack(alignment: .leading, spacing: 8) {
                FeatureRow(icon: "infinity", text: "Unlimited roasts")
                FeatureRow(icon: "paintpalette.fill", text: "All premium themes")
                FeatureRow(icon: "wand.and.stars", text: "Exclusive features")
                FeatureRow(icon: "rectangle.and.arrow.up.right.and.arrow.down.left", text: "No watermarks")
                FeatureRow(icon: "sparkles", text: "Priority support")
            }
            
            if let subscriptionProduct = subscriptionProduct {
                Button(action: { purchaseProduct(subscriptionProduct) }) {
                    HStack {
                        Image(systemName: "crown.fill")
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Subscribe to Pro")
                                .font(.headline.bold())
                            Text("Cancel anytime")
                                .font(.caption2)
                                .opacity(0.8)
                        }
                        Spacer()
                        Text("\(subscriptionProduct.displayPrice)/month")
                            .font(.headline.bold())
                    }
                    .foregroundColor(.white)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [.gold, .orange],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .gold.opacity(0.3), radius: 12, x: 0, y: 6)
                }
                .buttonStyle(.plain)
                .disabled(isLoading)
            }
            
            Text("Subscription auto-renews. Cancel anytime in Settings.")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
    
    var restorePurchasesButton: some View {
        VStack(spacing: 8) {
            Button("Restore Purchases") {
                restorePurchases()
            }
            .font(.subheadline)
            .foregroundColor(.secondary)
            .disabled(isLoading)
            
            Text("Already purchased? Restore your purchases here.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top)
    }
    
    // MARK: - Computed Properties
    
    var creditProducts: [Product] {
        premiumManager.products
            .filter { $0.id.contains("credits") }
            .sorted { extractCreditsCount($0.id) < extractCreditsCount($1.id) }
    }
    
    var themesProduct: Product? {
        premiumManager.products.first { $0.id == "roastforge.themes.premium" }
    }
    
    var subscriptionProduct: Product? {
        premiumManager.products.first { $0.id == "roastforge.subscription.monthly" }
    }
    
    // MARK: - Helper Methods
    
    private func extractCreditsCount(_ productID: String) -> Int {
        let components = productID.components(separatedBy: ".")
        return Int(components.last ?? "0") ?? 0
    }
    
    // MARK: - Purchase Methods
    
    private func purchaseProduct(_ product: Product) {
        isLoading = true
        
        Task {
            do {
                // Track purchase attempt
                await MainActor.run {
                    AnalyticsManager.shared.trackPurchaseAttempt(productId: product.id)
                }
                
                // Make the purchase
                try await premiumManager.purchase(product)
                
                // Track successful purchase
                await MainActor.run {
                    AnalyticsManager.shared.trackPurchaseSuccess(
                        productId: product.id,
                        price: product.displayPrice
                    )
                    isLoading = false
                }
                
                // Show success feedback
                showPurchaseSuccess(for: product)
                
            } catch StoreError.failedVerification {
                await MainActor.run {
                    purchaseError = "Purchase verification failed. Please try again."
                    isLoading = false
                }
            } catch {
                await MainActor.run {
                    purchaseError = "Purchase failed: \(error.localizedDescription)"
                    isLoading = false
                }
            }
        }
    }
    
    private func restorePurchases() {
        isLoading = true
        
        Task {
            await premiumManager.restorePurchases()
            await MainActor.run {
                isLoading = false
            }
        }
    }
    
    private func showPurchaseSuccess(for product: Product) {
        // You could show a success alert or toast here
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
}

// MARK: - Credit Product Card Component
struct CreditProductCard: View {
    let product: Product
    let onPurchase: () -> Void
    
    private var creditsCount: Int {
        let components = product.id.components(separatedBy: ".")
        return Int(components.last ?? "0") ?? 0
    }
    
    private var valueText: String {
        let pricePerCredit = (product.price as NSDecimalNumber).doubleValue / Double(creditsCount)
        return String(format: "$%.2f per roast", pricePerCredit)
    }
    
    private var isPopular: Bool {
        creditsCount == 30
    }
    
    var body: some View {
        Button(action: onPurchase) {
            VStack(spacing: 12) {
                // Popular badge
                if isPopular {
                    Text("MOST POPULAR")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(Capsule())
                }
                
                VStack(spacing: 4) {
                    Text("\(creditsCount)")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom)
                        )
                    
                    Text("Credits")
                        .font(.headline.bold())
                }
                
                VStack(spacing: 4) {
                    Text(product.displayPrice)
                        .font(.title2.bold())
                        .foregroundColor(.primary)
                    
                    Text(valueText)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                // Value proposition
                if creditsCount >= 30 {
                    Text("Best Value!")
                        .font(.caption.bold())
                        .foregroundColor(.green)
                } else if creditsCount >= 60 {
                    Text("Super Saver!")
                        .font(.caption.bold())
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 160)
            .background(.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isPopular ?
                            LinearGradient(colors: [.green, .green.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                            LinearGradient(colors: [.clear], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 2
                    )
            )
            .shadow(
                color: isPopular ? .green.opacity(0.2) : .clear,
                radius: isPopular ? 8 : 0,
                x: 0,
                y: 4
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(1.0)
        .animation(.spring(response: 0.3), value: isPopular)
    }
}

// MARK: - Mini Theme Card Component
struct MiniThemeCard: View {
    let theme: RoastTheme
    let unlocked: Bool
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.white.opacity(unlocked ? 0.12 : 0.06))
                    .frame(width: 60, height: 60)
                
                if unlocked {
                    Text(theme.emoji)
                        .font(.title2)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.title3)
                        .foregroundColor(.gray)
                }
            }
            
            Text(theme.rawValue)
                .font(.caption2.bold())
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 60)
        }
        .opacity(unlocked ? 1.0 : 0.6)
    }
}

// MARK: - Feature Row Component
struct FeatureRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.gold)
                .frame(width: 20)
            
            Text(text)
                .font(.subheadline)
            
            Spacer()
        }
    }
}

// MARK: - History Screen (Enhanced)
struct HistoryScreen: View {
    @EnvironmentObject var store: RoastStore
    
    var body: some View {
        NavigationView {
            List {
                if store.history.isEmpty {
                    ContentUnavailableView("No roasts yet", systemImage: "flame", description: Text("Cook one up on the Create tab."))
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(store.history) { item in
                        HistoryCard(item: item)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                    }
                    .onDelete { idx in store.history.remove(atOffsets: idx) }
                }
            }
            .listStyle(.plain)
            .navigationTitle("🔥 Roast History")
        }
    }
}

struct HistoryCard: View {
    @EnvironmentObject private var store: RoastStore
    
    let item: RoastItem
    
    @State private var saving = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if let data = item.imageJPEGData, let ui = UIImage(data: data) {
                Image(uiImage: ui)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 80, height: 80)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(radius: 3)
            } else {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    )
            }
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    HStack(spacing: 6) {
                        Text(item.theme.emoji)
                        Text(item.theme.rawValue)
                            .font(.caption.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(.white.opacity(0.1))
                            .clipShape(Capsule())
                    }
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Text(item.intensity.emoji)
                        Text(item.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Text(item.text)
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
            
            Button(action: saveRoastImage) {
                if saving {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .orange))
                        .frame(width: 30, height: 30)
                } else {
                    Image(systemName: "square.and.arrow.down")
                        .font(.title3)
                        .foregroundColor(.orange)
                        .frame(width: 30, height: 30)
                }
            }
            .buttonStyle(.plain)
            .disabled(saving)
        }
        .padding()
        .background(.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func saveRoastImage() {
        guard !saving else { return }
        saving = true
        
        Task {
            let renderer = ImageRenderer(content: MemeCard(image: item.imageJPEGData.flatMap { UIImage(data: $0) }, text: item.text).frame(width: 1080, height: 1350))
            if let img = renderer.uiImage {
                ShareSheet.present(items: [img])
            }
            await MainActor.run {
                saving = false
            }
        }
    }
}

// MARK: - About Screen (Enhanced)
struct AboutScreen: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 80))
                            .foregroundStyle(.orange.gradient)
                        
                        Text("RoastForge")
                            .font(.system(size: 42, weight: .black, design: .rounded))
                        
                        Text("The ultimate AI-powered roasting companion")
                            .font(.title3)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Features")
                            .font(.title2.bold())
                        
                        VStack(alignment: .leading, spacing: 12) {
                            FeatureRow(icon: "photo.on.rectangle.angled", text: "Smart image analysis")
                            FeatureRow(icon: "slider.horizontal.3", text: "Multiple intensity levels")
                            FeatureRow(icon: "paintpalette.fill", text: "15+ themed roast styles")
                            FeatureRow(icon: "square.and.arrow.up", text: "Instant meme creation")
                            FeatureRow(icon: "clock.arrow.circlepath", text: "Daily streak tracking")
                            FeatureRow(icon: "heart.fill", text: "Safe & fun humor")
                        }
                    }
                    .padding()
                    .background(.white.opacity(0.05))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    GroupBox("Privacy & Safety") {
                        Text("RoastForge is designed for fun, friendly roasting between friends. We use AI to ensure content stays playful and never crosses into harassment or hate speech. Always get consent before roasting friends' photos, and remember - the best roasts come from love! 💕")
                            .font(.subheadline)
                    }
                    
                    VStack(spacing: 8) {
                        Text("Made with 🔥 and SwiftUI")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text("Version 1.0.0")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(20)
            }
            .navigationTitle("About")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Enhanced Prompt Builder
enum BuildPrompt {
    static func make(intensity: RoastIntensity, style: RoastStyle, categories: [RoastCategory], theme: RoastTheme, hint: String) -> String {
        let cats = categories.map { $0.title.lowercased() }.joined(separator: ", ")
        let styleText: String
        switch style {
        case .oneLiner: styleText = "Write a single punchy one‑liner (max 20 words)."
        case .caption: styleText = "Write a short meme caption, 1–2 sentences."
        case .paragraph: styleText = "Write a short paragraph (2–4 sentences)."
        }
        let hintPart = hint.isEmpty ? "" : "\nExtra context about them: \(hint)."
        
        return """
        You are a playful roast comedian.
        Tone: humorous, never hateful.
        Intensity: \(intensity.title).
        Focus categories: \(cats).
        Theme: \(theme.rawValue) - \(theme.promptModifier)
        \(intensity.promptModifier)
        \(styleText)
        Avoid protected characteristics and personal attacks beyond lighthearted teasing.
        \(hintPart)
        """
    }
}

// MARK: - OpenAI Service (Enhanced)
final class OpenAIService {
    static let shared = OpenAIService()

    // For production, use environment variable or backend proxy
   //MARK: API
    private let chatURL = URL(string: "https://api.openai.com/v1/chat/completions")!

    func generateRoast(prompt: String, imageData: Data?) async throws -> String {
        var req = URLRequest(url: chatURL)
        req.httpMethod = "POST"
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var userContent: [[String: Any]] = [["type": "text", "text": prompt]]
        if let data = imageData {
            let base64 = data.base64EncodedString()
            userContent.append([
                "type": "image_url",
                "image_url": ["url": "data:image/jpeg;base64,\(base64)"]
            ])
        }

        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                ["role": "system", "content": "You are a funny roast generator. Keep it playful, avoid hate or harassment. If an image is provided, reference details in a lighthearted way."],
                ["role": "user", "content": userContent]
            ],
            "max_tokens": 120,
            "temperature": 0.9
        ]

        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, resp) = try await URLSession.shared.data(for: req)
        guard let http = resp as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        
        if http.statusCode != 200 {
            if let err = try? JSONDecoder().decode(OpenAIErrorResponse.self, from: data) {
                throw NSError(domain: "OpenAI", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: err.error.message])
            }
            throw NSError(domain: "OpenAI", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: String(data: data, encoding: .utf8) ?? "HTTP \(http.statusCode)"])
        }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        return decoded.choices.first?.message.content ?? ""
    }
}

// MARK: - API Models
struct OpenAIErrorResponse: Codable {
    struct APIError: Codable {
        let message: String
        let type: String?
        let param: String?
        let code: String?
    }
    let error: APIError
}

struct ChatResponse: Codable {
    struct Choice: Codable {
        struct Message: Codable {
            let role: String
            let content: String
        }
        let message: Message
    }
    let choices: [Choice]
}

// MARK: - UI Components
struct GlassBar: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon).foregroundStyle(.yellow)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).bold()
                Text(subtitle).font(.caption).foregroundColor(.white.opacity(0.8))
            }
            Spacer()
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct StreakPill: View {
    let count: Int
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "flame.fill")
            Text("\(max(count,1))")
        }
        .font(.caption.bold())
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(.orange.gradient.opacity(0.9))
        .clipShape(Capsule())
    }
}

struct SelectChip: View {
    let title: String
    let selected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption).padding(.horizontal, 10).padding(.vertical, 6)
                .background(selected ? .orange.opacity(0.9) : .white.opacity(0.12))
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct FlowWrap<Data: RandomAccessCollection, Content: View, ID: Hashable>: View where Data.Element: Hashable {
    var data: Data
    var id: KeyPath<Data.Element, ID>
    var content: (Data.Element) -> Content

    init(_ data: Data, id: KeyPath<Data.Element, ID>, @ViewBuilder content: @escaping (Data.Element) -> Content) {
        self.data = data; self.id = id; self.content = content
    }

    var body: some View {
        var width: CGFloat = 0; var height: CGFloat = 0
        return GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(Array(data), id: id) { item in
                    content(item)
                        .padding(4)
                        .alignmentGuide(.leading) { d in
                            if (abs(width - d.width) > geo.size.width) { width = 0; height -= d.height }
                            let result = width
                            if item.hashValue == data.first?.hashValue { width = 0 } else { width -= d.width }
                            return result
                        }
                        .alignmentGuide(.top) { _ in height }
                }
            }
        }
        .frame(height: 80)
    }
}

struct MemeCard: View {
    let image: UIImage?
    let text: String
    
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            if let ui = image {
                Image(uiImage: ui).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [.black, .orange], startPoint: .top, endPoint: .bottom)
            }
            LinearGradient(stops: [
                .init(color: .black.opacity(0.0), location: 0.3),
                .init(color: .black.opacity(0.6), location: 1.0)
            ], startPoint: .top, endPoint: .bottom)
            VStack(alignment: .leading, spacing: 8) {
                Text(text)
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(radius: 4)
            }
            .padding(16)
        }
        .frame(maxWidth: .infinity, minHeight: 300, maxHeight: 420)
    }
}

struct FlameButtonStyle: ButtonStyle {
    var tint: Color = .orange
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.bold())
            .padding(.horizontal, 14).padding(.vertical, 10)
            .background(tint.gradient.opacity(configuration.isPressed ? 0.7 : 1.0))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .shadow(color: tint.opacity(0.5), radius: configuration.isPressed ? 2 : 6, y: 3)
    }
}

// MARK: - Background Animation
struct AnimatedFireBackground: View {
    @State private var animate = false
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.black, .black, .red.opacity(0.3)], startPoint: .top, endPoint: .bottom)
            ForEach(0..<18, id: \.self) { i in
                Circle()
                    .fill(Gradient(colors: [.orange.opacity(0.15), .red.opacity(0.05)]))
                    .frame(width: CGFloat.random(in: 80...180), height: CGFloat.random(in: 80...180))
                    .blur(radius: 24)
                    .offset(x: animate ? CGFloat.random(in: -160...160) : CGFloat.random(in: -160...160),
                            y: animate ? CGFloat.random(in: -320...80) : CGFloat.random(in: 80...340))
                    .animation(.easeInOut(duration: Double.random(in: 6...12)).repeatForever(autoreverses: true), value: animate)
            }
        }
        .ignoresSafeArea()
        .onAppear { animate = true }
    }
}

// MARK: - Pickers (Photos & Camera)
struct PhotoPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.filter = .images
        config.selectionLimit = 1
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    final class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker
        init(_ parent: PhotoPicker) { self.parent = parent }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider else { return }
            provider.loadObject(ofClass: UIImage.self) { obj, _ in
                DispatchQueue.main.async { self.parent.image = obj as? UIImage }
            }
        }
    }
}

struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> Coordinator { Coordinator(self) }
    
    final class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: CameraPicker
        init(_ parent: CameraPicker) { self.parent = parent }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            picker.dismiss(animated: true)
            if let img = info[.originalImage] as? UIImage { parent.image = img }
        }
    }
}

// MARK: - Share Sheet helper
enum ShareSheet {
    static func present(items: [Any]) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController else { return }
        let vc = UIActivityViewController(activityItems: items, applicationActivities: nil)
        root.present(vc, animated: true)
    }
}

// MARK: - Color Extensions
extension Color {
    static let gold = Color(red: 1.0, green: 0.84, blue: 0.0)
}

// MARK: - Product Configuration (Add to App Store Connect)
/*
 Product IDs to configure in App Store Connect:
 
 1. roastforge.credits.10
    - Type: Consumable
    - Price: $0.99
    - Description: "10 Roast Credits - Fuel your burns!"
 
 2. roastforge.credits.30
    - Type: Consumable
    - Price: $2.99
    - Description: "30 Roast Credits - Most Popular!"
 
 3. roastforge.credits.60
    - Type: Consumable
    - Price: $4.99
    - Description: "60 Roast Credits - Best Value!"
 
 4. roastforge.themes.premium
    - Type: Non-Consumable
    - Price: $2.99
    - Description: "Unlock all premium roast themes!"
 
 5. roastforge.subscription.monthly
    - Type: Auto-Renewable Subscription
    - Price: $2.99/month
    - Description: "RoastForge Pro - Unlimited roasts & premium features"
*/

// MARK: - Usage Instructions & Setup Guide
/*
 SETUP INSTRUCTIONS:
 
 1. API KEY SETUP:
    - Replace "your-openai-api-key-here" with your actual OpenAI API key
    - For production, use environment variables or backend proxy
    - Never ship API keys in the app binary
 
 2. APP STORE CONNECT SETUP:
    - Create products with the IDs listed above
    - Configure pricing for your target markets
    - Set up subscription groups for Pro subscription
    - Add screenshots and app store metadata
 
 3. TESTING:
    - Test with StoreKit Configuration file in Xcode
    - Test all purchase flows before release
    - Verify credit system works correctly
    - Test theme unlocking functionality
 
 4. DEPLOYMENT:
    - Add privacy policy URL
    - Configure app tracking transparency if needed
    - Set up analytics (optional)
    - Submit for App Store review
 
 5. MARKETING FEATURES TO ADD:
    - Push notifications for daily credits refresh
    - Referral system (share app, get credits)
    - Social sharing improvements
    - User reviews/ratings prompts
    - Seasonal theme promotions
*/

// MARK: - Future Enhancement Ideas
/*
 MONETIZATION ENHANCEMENTS:
 
 1. ADDITIONAL REVENUE STREAMS:
    - Premium meme templates
    - Voice roasts (text-to-speech)
    - Video roast creation
    - Custom AI personalities
    - Brand partnerships for themed roasts
 
 2. ENGAGEMENT FEATURES:
    - Roast battles (users vote)
    - Weekly roast challenges
    - Leaderboards and achievements
    - Social feeds for sharing roasts
    - Friend system and direct roasting
 
 3. TECHNICAL IMPROVEMENTS:
    - Background processing for roast generation
    - Offline mode with pre-generated roasts
    - Better image analysis and face detection
    - Custom roast training based on user feedback
    - Multi-language support
 
 4. BUSINESS FEATURES:
    - Corporate team building packages
    - Event-specific roast packages (weddings, birthdays)
    - Influencer collaboration tools
    - White-label licensing
    - API for third-party integrations
*/

// MARK: - Performance Optimizations
extension OpenAIService {
    // Cache for reducing API calls
    private static var roastCache: [String: String] = [:]
    
    func generateRoastCached(prompt: String, imageData: Data?) async throws -> String {
        // Create cache key from prompt + image hash
        var cacheKey = prompt
        if let data = imageData {
            cacheKey += "_\(data.hashValue)"
        }
        
        // Check cache first
        if let cached = Self.roastCache[cacheKey] {
            return cached
        }
        
        // Generate new roast
        let result = try await generateRoast(prompt: prompt, imageData: imageData)
        
        // Cache result (limit cache size)
        if Self.roastCache.count > 50 {
            Self.roastCache.removeAll()
        }
        Self.roastCache[cacheKey] = result
        
        return result
    }
}

// MARK: - Analytics Helper (Optional)
class AnalyticsManager {
    static let shared = AnalyticsManager()
    
    private init() {}
    
    func track(event: String, parameters: [String: Any] = [:]) {
        // Implement your analytics provider here
        // Examples: Firebase, Mixpanel, Amplitude, etc.
        print("📊 Analytics: \(event) - \(parameters)")
    }
    
    // Common events to track
    func trackRoastGenerated(theme: RoastTheme, intensity: RoastIntensity, hasImage: Bool) {
        track(event: "roast_generated", parameters: [
            "theme": theme.rawValue,
            "intensity": intensity.rawValue,
            "has_image": hasImage
        ])
    }
    
    func trackPurchaseAttempt(productId: String) {
        track(event: "purchase_attempt", parameters: ["product_id": productId])
    }
    
    func trackPurchaseSuccess(productId: String, price: String) {
        track(event: "purchase_success", parameters: [
            "product_id": productId,
            "price": price
        ])
    }
    
    func trackThemeUnlockAttempt(theme: RoastTheme) {
        track(event: "theme_unlock_attempt", parameters: ["theme": theme.rawValue])
    }
    
    func trackUserRetention(day: Int) {
        track(event: "user_retention", parameters: ["day": day])
    }
    
    func trackShareAttempt(theme: RoastTheme) {
        track(event: "share_attempt", parameters: ["theme": theme.rawValue])
    }
}

// MARK: - Error Handling Improvements
enum RoastError: LocalizedError {
    case noCredits
    case apiKeyMissing
    case networkError
    case invalidResponse
    case themeLocked
    case rateLimited
    case moderationBlocked
    
    var errorDescription: String? {
        switch self {
        case .noCredits:
            return "No credits remaining. Get more credits to continue roasting!"
        case .apiKeyMissing:
            return "API configuration error. Please contact support."
        case .networkError:
            return "Network error. Check your internet connection and try again."
        case .invalidResponse:
            return "Received invalid response. Please try again."
        case .themeLocked:
            return "This theme is locked. Upgrade to unlock all themes!"
        case .rateLimited:
            return "Too many requests. Please wait a moment and try again."
        case .moderationBlocked:
            return "Content blocked by safety filters. Try a different image or approach."
        }
    }
}

// MARK: - Notification Manager for Daily Credits
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            if granted {
                self.scheduleDailyCreditNotification()
                self.scheduleStreakReminder()
            }
        }
    }
    
    private func scheduleDailyCreditNotification() {
        let content = UNMutableNotificationContent()
        content.title = "🔥 Free Credits Refilled!"
        content.body = "Your daily roast credits have been refilled. Time to roast some friends!"
        content.sound = .default
        content.badge = 1
        
        var dateComponents = DateComponents()
        dateComponents.hour = 9 // 9 AM daily
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "daily_credits", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    private func scheduleStreakReminder() {
        let content = UNMutableNotificationContent()
        content.title = "🔥 Don't Break Your Streak!"
        content.body = "Keep your roasting streak alive - create a roast today!"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 18 // 6 PM daily
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "streak_reminder", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
    
    func scheduleSeasonalPromotion(theme: RoastTheme) {
        let content = UNMutableNotificationContent()
        content.title = "🎉 Limited Time Theme!"
        content.body = "\(theme.rawValue) theme is now available - don't miss out!"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        let request = UNNotificationRequest(identifier: "seasonal_\(theme.rawValue)", content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request)
    }
}

// MARK: - Preview Provider
#Preview("Root View") {
    RootView()
}

#Preview("Store Screen") {
    StoreScreen()
        .environmentObject(PremiumManager.shared)
}

#Preview("Theme Card") {
    ThemeCard(
        theme: .valentine,
        isSelected: false,
        canUse: false,
        onTap: {}
    )
}

