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
import Vortex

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
    // Changed from a single text to multiple roast texts
    let texts: [String]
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

// MARK: - Enhanced Premium Manager with Full Subscription Support
@MainActor
class PremiumManager: NSObject, ObservableObject {
    static let shared = PremiumManager()
    static let maxFreeCreditsPerDay = 3
    
    @Published var products: [Product] = []
    @Published var purchasedProducts: Set<String> = []
    @Published var credits: Int = 0
    @Published var freeCreditsRemaining: Int = 3
    @Published var hasPremiumThemes: Bool = false
    @Published var hasActiveSubscription: Bool = false // New property
    @Published var subscriptionExpiryDate: Date? = nil // New property
    @Published var isLoading = false
    
    private let productIDs: Set<String> = [
        "roastforge.credits.10",
        "roastforge.credits.30",
        "roastforge.credits.60",
        "roastforge.credits.200",
        "roastforge.themes.premium",
        "roastforge.subscription.weekly",
        "roastforge.subscription.monthly",
        "roastforge.subscription.yearly",
    ]
    
    override init() {
        super.init()
        loadUserData()
        Task {
            await requestProducts()
            await updateCustomerProductStatus()
            await checkSubscriptionStatus() // Check subscription on init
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
        case "roastforge.subscription.weekly":
            hasPremiumThemes = purchased
            hasActiveSubscription = purchased
        case "roastforge.subscription.monthly":
            hasPremiumThemes = purchased
            hasActiveSubscription = purchased
        case "roastforge.subscription.yearly":
            hasPremiumThemes = purchased
            hasActiveSubscription = purchased
        case "roastforge.credits.10":
            if purchased { addCredits(10) }
        case "roastforge.credits.30":
            if purchased { addCredits(30) }
        case "roastforge.credits.60":
            if purchased { addCredits(60) }
        case "roastforge.credits.200":
            if purchased { addCredits(200) }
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
            
            // If it's any subscription, refresh the subscription status
            if transaction.productID == "roastforge.subscription.weekly" ||
                transaction.productID == "roastforge.subscription.monthly" ||
                transaction.productID == "roastforge.subscription.yearly" {
                await checkSubscriptionStatus()
            }
            
        case .userCancelled, .pending:
            break
        default:
            break
        }
    }
    
    func canUseTheme(_ theme: RoastTheme) -> Bool {
        return !theme.isPremium || hasPremiumThemes || hasActiveSubscription
    }
    
    func canGenerate() -> Bool {
        return freeCreditsRemaining > 0 || credits > 0 || hasActiveSubscription
    }
    
    func useCredit() {
        // If user has active subscription, don't consume credits
        if hasActiveSubscription {
            return
        }
        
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
        UserDefaults.standard.set(hasActiveSubscription, forKey: "hasActiveSubscription")
        UserDefaults.standard.set(Array(purchasedProducts), forKey: "purchasedProducts")
        if let expiryDate = subscriptionExpiryDate {
            UserDefaults.standard.set(expiryDate, forKey: "subscriptionExpiryDate")
        }
    }
    
    private func loadUserData() {
        credits = UserDefaults.standard.integer(forKey: "credits")
        freeCreditsRemaining = UserDefaults.standard.integer(forKey: "freeCredits")
        if freeCreditsRemaining == 0 { freeCreditsRemaining = 3 }
        hasPremiumThemes = UserDefaults.standard.bool(forKey: "hasPremiumThemes")
        hasActiveSubscription = UserDefaults.standard.bool(forKey: "hasActiveSubscription")
        subscriptionExpiryDate = UserDefaults.standard.object(forKey: "subscriptionExpiryDate") as? Date
        let purchasedArray = UserDefaults.standard.array(forKey: "purchasedProducts") as? [String] ?? []
        purchasedProducts = Set(purchasedArray)
        
        refreshFreeCredits()
    }
    
    // Enhanced subscription status checking for weekly, monthly, yearly
    func checkSubscriptionStatus() async {
        var foundActiveSubscription = false
        var latestExpiryDate: Date? = nil
        
        for await result in Transaction.currentEntitlements {
            do {
                let transaction = try Self.checkVerified(result)
                if transaction.productID == "roastforge.subscription.weekly" ||
                   transaction.productID == "roastforge.subscription.monthly" ||
                   transaction.productID == "roastforge.subscription.yearly" {
                    // Check if subscription is active
                    if let expirationDate = transaction.expirationDate {
                        if expirationDate > Date() {
                            foundActiveSubscription = true
                            if let currentLatest = latestExpiryDate {
                                if expirationDate > currentLatest {
                                    latestExpiryDate = expirationDate
                                }
                            } else {
                                latestExpiryDate = expirationDate
                            }
                        }
                    } else {
                        // No expiration date means it's active (shouldn't happen for subscriptions)
                        foundActiveSubscription = true
                    }
                }
            } catch {
                print("Failed to verify subscription: \(error)")
            }
        }
        
        await MainActor.run {
            hasActiveSubscription = foundActiveSubscription
            subscriptionExpiryDate = latestExpiryDate
            
            // If subscription is active, user gets premium themes
            if hasActiveSubscription {
                hasPremiumThemes = true
            }
            
            saveUserData()
        }
    }
    
    // Restore purchases functionality
    func restorePurchases() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            try await AppStore.sync()
            await updateCustomerProductStatus()
            await checkSubscriptionStatus()
        } catch {
            print("Failed to restore purchases: \(error)")
        }
    }
    
    // Check if user has unlimited roasts
    var hasUnlimitedRoasts: Bool {
        return hasActiveSubscription
    }
    
    // Get subscription status text
    var subscriptionStatusText: String {
        if hasActiveSubscription {
            if let expiryDate = subscriptionExpiryDate {
                let formatter = DateFormatter()
                formatter.dateStyle = .medium
                return "Active until \(formatter.string(from: expiryDate))"
            } else {
                return "Active"
            }
        } else {
            return "Not subscribed"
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
        do {
            let data = try JSONEncoder().encode(history)
            UserDefaults.standard.set(data, forKey: historyKey)
        } catch {
            print("Persist error: \(error)")
        }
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
    
    // New state to show overlay when no image is selected
    @State private var showNoImageOverlay = false

    @State private var copySuccessIndex: Int? = nil
    
    // New state for random roasting phrases during loading
    @State private var currentSummonPhrase: String = RoastSummonPhrases.random()

    var body: some View {
     
            ZStack {
                
                AnimatedFireBackground()
                
              
                ScrollView (showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        creditsDisplay
                        imagePicker
                        themeSelection
                        intensityRow
                        actionButton
                    }
                    .padding(16)
                }
                
                // Overlay displayed when user tries to roast without an image
                if showNoImageOverlay {
                    Color.black.opacity(0.85)
                        .ignoresSafeArea()
                        .transition(.move(edge: .bottom))
                        .zIndex(110)
                    
                    VStack(spacing: 24) {
                        Image(systemName: "flame.fill")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 120, height: 120)
                            .foregroundStyle(
                                LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom)
                            )
                            .shadow(color: .orange.opacity(0.9), radius: 20)
                        
                        Text("Hey, where’s the pic? 🔥")
                            .font(.title.bold())
                            .foregroundColor(.orange)
                            .shadow(color: .orange.opacity(0.9), radius: 10)
                        
                        Text("Add a friend’s photo to get the roast started!")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.85))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                        
                        HStack(spacing: 24) {
                            Button {
                                showPicker = true
                                showNoImageOverlay = false
                            } label: {
                                VStack {
                                    Image(systemName: "photo")
                                        .font(.largeTitle)
                                    Text("Gallery")
                                        .font(.headline)
                                }
                                .foregroundColor(.orange)
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .shadow(color: .orange.opacity(0.7), radius: 10, x: 0, y: 6)
                            }
                            .buttonStyle(.plain)
                            
                            Button {
                                showCamera = true
                                showNoImageOverlay = false
                            } label: {
                                VStack {
                                    Image(systemName: "camera")
                                        .font(.largeTitle)
                                    Text("Camera")
                                        .font(.headline)
                                }
                                .foregroundColor(.red)
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                                .shadow(color: .red.opacity(0.7), radius: 10, x: 0, y: 6)
                            }
                            .buttonStyle(.plain)
                        }
                        
                        Button("Dismiss") {
                            withAnimation {
                                showNoImageOverlay = false
                            }
                        }
                        .font(.headline.bold())
                        .padding(.top, 24)
                        .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(32)
                    .background(
                        RoundedRectangle(cornerRadius: 28)
                            .fill(Color.black.opacity(0.85))
                            .shadow(color: .orange.opacity(0.8), radius: 24)
                    )
                    .padding(24)
                    .zIndex(111)
                    .onTapGesture {
                        // Dismiss overlay on tapping outside buttons after a short delay
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            withAnimation {
                                showNoImageOverlay = false
                            }
                        }
                    }
                }
            }
          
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
                                Text(currentSummonPhrase)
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
        
        .sheet(isPresented: $showPicker) {
            PhotoPicker(image: $selectedUIImage)
                .onDisappear {
                    // Close no-image overlay when picker dismissed (in case user picked or cancelled)
                    showNoImageOverlay = false
                }
        }
        .sheet(isPresented: $showCamera) {
            CameraPicker(image: $selectedUIImage)
                .onDisappear {
                    // Close no-image overlay when picker dismissed
                    showNoImageOverlay = false
                }
        }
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
                }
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
            HStack {
                Text("Create Roast")
                    .font(.custom("NeueHaasDisplay-Bold", size: 34))
                    .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom))
                Spacer()
            }
            HStack {
                Text("Upload a photo, pick the burn level, and let the flames begin!")
                    .font(.subheadline).foregroundColor(.white.opacity(0.7))
                Spacer()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Enhanced Credits Display Component
    var creditsDisplay: some View {
        VStack(spacing: 12) {
            // Subscription status at the top if active
            if premiumManager.hasActiveSubscription {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("RoastForge Pro")
                            .font(.caption.bold())
                            .foregroundColor(.gold)
                        Text("Unlimited roasts!")
                            .font(.caption2)
                            .foregroundColor(.gold.opacity(0.8))
                    }
                    Spacer()
                    Image(systemName: "infinity")
                        .foregroundColor(.gold)
                        .font(.title3)
                }
                .padding(12)
                .background(
                    LinearGradient(
                        colors: [.gold.opacity(0.2), .yellow.opacity(0.1)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gold.opacity(0.3), lineWidth: 1)
                )
            } else {
                // Regular credits display for non-subscribers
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
                            RoastTokenFlame(
                                currentTokens: premiumManager.credits,
                                maxTokens: 60
                            )
                            Text("Paid")
                                .font(.caption2).foregroundColor(.orange)
                        }
                    }
                    Spacer()
                  
                        Text("Get Pro")
                            .font(.caption.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.gold.gradient)
                            .clipShape(Capsule())
                            .onTapGesture {
                                navigateToStore = true
                            }
                    
                    .buttonStyle(.plain)
                }
                .padding(12)
                .background(.white.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    var imagePicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let ui = selectedUIImage {
                ZStack(alignment: .bottomLeading) {
                    Image(uiImage: ui)
                        .resizable().scaledToFill()
                        .frame(width: UIScreen.main.bounds.width * 0.95, height: 280)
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
                    .frame(width: UIScreen.main.bounds.width * 0.95, height: 280)
                    .overlay(
                        VStack(spacing: 10) {
                            Image(systemName: "photo.on.rectangle.angled").font(.system(size: 44))
                            Text("Add a friend's photo")
                                .font(.headline)
                            Text("Use gallery or camera")
                                .font(.caption).foregroundColor(.white.opacity(0.6))
                            HStack {
                                Button {
                                    showPicker = true
                                    showNoImageOverlay = false
                                } label: {
                                    Label("Gallery", systemImage: "photo")
                                }
                                .buttonStyle(FlameButtonStyle(tint: .orange))
                                Button {
                                    showCamera = true
                                    showNoImageOverlay = false
                                } label: {
                                    Label("Camera", systemImage: "camera")
                                }
                                .buttonStyle(FlameButtonStyle(tint: .red))
                            }
                            .padding(.top, 4)
                        }
                    )
            }
//            TextField("Optional hint (e.g. loves Fortnite, tiny car)", text: $friendHint)
//                .textFieldStyle(.roundedBorder)
//                .font(.callout)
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
        Button(action: {
            // If no image selected, show overlay instead of generating
            if selectedUIImage == nil {
                withAnimation {
                    showNoImageOverlay = true
                }
            } else {
                currentSummonPhrase = RoastSummonPhrases.random()
                generateRoast()
            }
        }) {
            HStack {
                Image(systemName: "flame.fill")
                Text(actionButtonTitle).bold()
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
        // Disable button visually if no image selected
        .disabled(selectedUIImage == nil)
    }
    
    // MARK: - Helper computed property for action button title
    /// Returns a quirky and context-aware button title based on the current roast intensity and theme selection
    private var actionButtonTitle: String {
        // If intensity is extreme, return the max phrase
        if intensity == .extreme {
            return "Roast To Oblivion!"
        }
        
        // Base phrases by intensity level
        let basePhrase: String
        switch intensity {
        case .medium:
            basePhrase = "Heat Me Up"
        case .high:
            basePhrase = "Show Me That Heat"
        case .extreme:
            basePhrase = "Roast Me To Oblivion!"
        }
        
        // Combined short text
        return "\(basePhrase)"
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
                
                let newItem = RoastItem(
                    id: UUID(),
                    date: Date(),
                    texts: generatedRoasts,
                    intensity: intensity,
                    style: style,
                    categories: Array(categories),
                    theme: selectedTheme,
                    imageJPEGData: selectedUIImage?.jpegData(compressionQuality: 0.85)
                )
                
                await MainActor.run {
                    withAnimation {
                        outputs = generatedRoasts
                        loading = false
                        showResultOverlay = true
                        store.add(newItem)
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

// MARK: - Debug Store Screen to Show Purchase Options (Updated)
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
                    
                    // Debug info to see what's happening
                    debugSection
                    
                    if premiumManager.products.isEmpty {
                        loadingView
                    } else {
                        creditsSection
                        themesSection
                        restorePurchasesButton
                    }
                }
                .padding(16)
            }
            .navigationTitle("🔥 Roast Forge Store")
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
    }
    
    // Debug section to see what's loaded
    var debugSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Debug Info")
                .font(.headline)
                .foregroundColor(.yellow)
            
            Text("Products loaded: \(premiumManager.products.count)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("Subscription products: \(subscriptionProducts.map { $0.id }.joined(separator: ", "))")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("Has active subscription: \(premiumManager.hasActiveSubscription)")
                .font(.caption)
                .foregroundColor(.secondary)
                
            ForEach(premiumManager.products, id: \.id) { product in
                Text("Product: \(product.id) - \(product.displayPrice)")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(.yellow.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    var header: some View {
        VStack(spacing: 12) {
            AnimatedFlameView()
               .frame(height: 100)
            
            Text("Fuel Your Roasting Fire!")
                .font(.title2.bold())
                .multilineTextAlignment(.center)
            
            Text("Get more credits and unlock premium themes to keep the burns coming.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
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
    
    // UPDATED creditsSection to include subscriptions and credits together in the grid
    var creditsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "bolt.circle.fill")
                    .foregroundColor(.yellow)
                Text("Credits & Pro")
                    .font(.title2.bold())
                Spacer()
            }
            
            Text("Each roast costs 1 credit. Get 3 free credits daily!")
                .font(.caption)
                .foregroundColor(.secondary)
            
            // Combine credit products and subscription products (only weekly and yearly)
            let availableProducts = creditProducts + subscriptionProductsFiltered
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(availableProducts, id: \.id) { product in
                    if subscriptionProductIDs.contains(product.id) {
                        // Subscription product card with flip animation and extra UI
                        CreditProductCard(
                            product: product,
                            isSubscription: true,
                            isBestValue: product.id == "roastforge.subscription.yearly"
                        ) {
                            purchaseProduct(product)
                        }
                    } else {
                        // Regular credit product card
                        CreditProductCard(
                            product: product,
                            isSubscription: false,
                            isBestValue: false,
                            onPurchase: {
                                purchaseProduct(product)
                            }
                        )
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
    
    var restorePurchasesButton: some View {
        VStack(spacing: 8) {
            Button("Restore Purchases") {
                restorePurchases()
            }
            .font(.subheadline)
            .foregroundColor(.accentColor)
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
    
    // Only weekly and yearly subscriptions shown in grid with credit products
    var subscriptionProductsFiltered: [Product] {
        premiumManager.products.filter { subscriptionProductIDs.contains($0.id) }
            .sorted { $0.id < $1.id }
    }
    
    var subscriptionProducts: [Product] {
        premiumManager.products.filter { $0.id == "roastforge.subscription.weekly" || $0.id == "roastforge.subscription.monthly" || $0.id == "roastforge.subscription.yearly" }
    }
    
    let subscriptionProductIDs: Set<String> = [
        "roastforge.subscription.weekly",
        "roastforge.subscription.yearly"
        // monthly is currently excluded from UI purchase options as per instructions
    ]
    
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
                try await premiumManager.purchase(product)
                await MainActor.run {
                    isLoading = false
                }
                showPurchaseSuccess(for: product)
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
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
}



// MARK: - Credit Product Card Component (Updated to support subscriptions with flip animation)
struct CreditProductCard: View {
    @EnvironmentObject var premiumManager: PremiumManager
    let product: Product
    let isSubscription: Bool
    let isBestValue: Bool
    let onPurchase: () -> Void
    
    @State private var isFlipped = false
    @State private var animate3d = false
    
    private var creditsCount: Int {
        let components = product.id.components(separatedBy: ".")
        return Int(components.last ?? "0") ?? 0
    }
    
    // Price per credit for consumables
    private var valueText: String {
        guard !isSubscription else { return subscriptionDurationText }
        let pricePerCredit = (product.price as NSDecimalNumber).doubleValue / Double(creditsCount)
        return String(format: "$%.2f per roast", pricePerCredit)
    }
    
    // Subscription duration text for subscription cards
    private var subscriptionDurationText: String {
        switch product.id {
        case "roastforge.subscription.weekly": return "Weekly"
        case "roastforge.subscription.yearly": return "Yearly"
        default: return ""
        }
    }
    
    var body: some View {
        ZStack {
            // Front of card
            frontCard
                .opacity(isFlipped ? 0.0 : 1.0)
            
            // Back of card for subscriptions only
            if isSubscription {
                backCard
                    .opacity(isFlipped ? 1.0 : 0.0)
            }
        }
        .modifier(FlipEffect(flipped: $isFlipped, angle: animate3d ? 180 : 0, axis: (x: 0, y: 1)))
        .onTapGesture {
            if isSubscription {
                if isFlipped {
                    // Flip back to front
                    withAnimation(.easeInOut(duration: 0.8)) {
                        animate3d = false
                    }
                } else {
                    // Flip front to back
                    withAnimation(.easeInOut(duration: 0.8)) {
                        animate3d = true
                    }
                }
            } else {
                // For credit cards, just purchase on tap
                onPurchase()
            }
        }
        .disabled(isSubscription && premiumManager.hasActiveSubscription && !isFlipped)
        .opacity(isSubscription && premiumManager.hasActiveSubscription && !isFlipped ? 0.8 : 1.0)
        .environmentObject(premiumManager)
        .animation(.easeInOut, value: isFlipped)
        .onChange(of: isFlipped) { _, newValue in
            if newValue {
                // Auto-flip back after 5 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        animate3d = false
                    }
                }
            }
        }
    }
    
    private var frontCard: some View {
        VStack(spacing: 8) {
            // Badge and info area
            HStack {
                if isSubscription {
                    if isBestValue {
                        Text("AMAZING VALUE")
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(Capsule())
                    } else {
                        Text(subscriptionDurationText.uppercased())
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                LinearGradient(colors: [.gold, .orange], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(Capsule())
                    }
                } else {
                    if creditsCount == 30 {
                        Text("MOST POPULAR")
                            .font(.caption2.bold())
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(
                                LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(Capsule())
                    } else {
                        // Invisible spacer to maintain consistent height
                        Text("PLACEHOLDER")
                            .font(.caption2.bold())
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .opacity(0)
                    }
                }
                
                Spacer()
                
                if isSubscription {
                    Button(action: {
                        if isFlipped {
                            withAnimation(.easeInOut(duration: 0.8)) {
                                animate3d = false
                            }
                        } else {
                            withAnimation(.easeInOut(duration: 0.8)) {
                                animate3d = true
                            }
                        }
                    }) {
                        Image(systemName: "info.circle.fill")
                            .font(.caption)
                            .foregroundColor(.gold)
                            .background(Circle().fill(.white.opacity(0.2)))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 20) // Fixed height for badge area
            
            VStack(spacing: 4) {
                if isSubscription {
                    // Crown image for yearly subscription
                    if product.id == "roastforge.subscription.yearly" {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(colors: [.green, .green.opacity(0.9)], startPoint: .top, endPoint: .bottom)
                            )
                    } else {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(colors: [.gold, .orange], startPoint: .top, endPoint: .bottom)
                            )
                    }
                    
                    Text(product.id == "roastforge.subscription.yearly" ? "Yearly Subscription" : "Weekly Subscription")
                        .font(.subheadline.bold())
                } else {
                    Text("\(creditsCount)")
                        .font(.system(size: 32, weight: .black))
                        .foregroundStyle(
                            LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom)
                        )
                    
                    Text("Credits")
                        .font(.subheadline.bold())
                }
            }
            .frame(height: 60) // Fixed height for icon display
            
            VStack(spacing: 2) {
                if isSubscription {
                    if premiumManager.hasActiveSubscription {
                        Text("Active")
                            .font(.headline.bold())
                            .foregroundColor(.green)
                    } else {
                        Text(product.displayPrice)
                            .font(.headline.bold())
                            .foregroundColor(.primary)
                    }
                    
                    Text("Unlimited roasts")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                } else {
                    Text(product.displayPrice)
                        .font(.headline.bold())
                        .foregroundColor(.primary)
                    
                    Text(valueText)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            .frame(height: 40) // Fixed height for price section
            
            // Value proposition
            VStack {
                if isSubscription {
                    if premiumManager.hasActiveSubscription {
                        Text("Subscribed!")
                            .font(.caption.bold())
                            .foregroundColor(.green)
                    } else {
                        Text("Best Deal!")
                            .font(.caption.bold())
                            .foregroundColor(.gold)
                    }
                } else {
                    
                    if creditsCount == 200 {
                        Text("Mega Savings!")
                            .font(.caption.bold())
                            .foregroundColor(.orange)
                    } else if creditsCount >= 60 {
                        Text("Super Saver!")
                            .font(.caption.bold())
                            .foregroundColor(.blue)
                    } else if creditsCount >= 30 {
                        Text("Great Value!")
                            .font(.caption.bold())
                            .foregroundColor(.green)
                    } else {
                        Text("PLACEHOLDER")
                            .font(.caption.bold())
                            .opacity(0)
                    }
                }
            }
            .frame(height: 16) // Fixed height for value prop
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, minHeight: 180, maxHeight: 180) // Fixed height
        .background(
            backgroundGradient
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(borderGradient, lineWidth: 2)
        )
        .shadow(
            color: shadowColor,
            radius: 8,
            x: 0,
            y: 4
        )
    }
    
    private var backCard: some View {
        VStack(spacing: 6) {
            // Header
            HStack {
                Text("Pro Benefits")
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        LinearGradient(colors: [.gold, .orange], startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(Capsule())
                
                Spacer()
                
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.8)) {
                        animate3d = false
                    }
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.gold)
                }
                .buttonStyle(.plain)
            }
            .padding(.top)
           
            Spacer()
            
            // Benefits list
            VStack(alignment: .leading, spacing: 4) {
                BenefitRow(icon: "infinity", text: "Unlimited roasts")
                BenefitRow(icon: "paintpalette.fill", text: "All premium themes")
            }
          
            
           Spacer()
            
            VStack(spacing: 4) {
                Text("Cancel anytime")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text("Tap to subscribe")
                    .font(.caption.bold())
                    .foregroundColor(.gold)
            }
            .padding(.bottom)
          
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, minHeight: 180, maxHeight: 180)
        .background(
            LinearGradient(colors: [.gold.opacity(0.2), .orange.opacity(0.15)], startPoint: .top, endPoint: .bottom)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(
                    LinearGradient(colors: [.gold, .orange], startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 2
                )
        )
        .shadow(
            color: .gold.opacity(0.3),
            radius: 8,
            x: 0,
            y: 4
        )
        .onTapGesture {
            onPurchase()
        }
    }
    
    // Background gradient depends on subscription state and product type
    private var backgroundGradient: LinearGradient {
        if isSubscription {
            if premiumManager.hasActiveSubscription {
                return LinearGradient(colors: [.green.opacity(0.2), .green.opacity(0.1)], startPoint: .top, endPoint: .bottom)
            } else {
                return LinearGradient(colors: [.gold.opacity(0.15), .orange.opacity(0.1)], startPoint: .top, endPoint: .bottom)
            }
        } else {
            return LinearGradient(colors: [.white.opacity(0.08)], startPoint: .top, endPoint: .bottom)
        }
    }
    
    private var borderGradient: LinearGradient {
        if isSubscription {
            return LinearGradient(colors: [.gold, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
        } else {
            if creditsCount == 30 {
                return LinearGradient(colors: [.green, .green.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
            } else {
                return LinearGradient(colors: [.clear], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
    }
    
    private var shadowColor: Color {
        if isSubscription {
            return .gold.opacity(0.3)
        } else {
            return creditsCount == 30 ? .green.opacity(0.2) : .clear
        }
    }
}

// MARK: - 3D Flip Effect
struct FlipEffect: GeometryEffect {
    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }
    
    @Binding var flipped: Bool
    var angle: Double
    let axis: (x: CGFloat, y: CGFloat)
    
    func effectValue(size: CGSize) -> ProjectionTransform {
        DispatchQueue.main.async {
            self.flipped = self.angle >= 90 && self.angle < 270
        }
        
        let tweakedAngle = flipped ? -180 + angle : angle
        let a = CGFloat(Angle(degrees: tweakedAngle).radians)
        
        var transform3d = CATransform3DIdentity
        transform3d.m34 = -1/max(size.width, size.height)
        
        transform3d = CATransform3DRotate(transform3d, a, axis.x, axis.y, 0)
        transform3d = CATransform3DTranslate(transform3d, -size.width/2.0, -size.height/2.0, 0)
        
        let affineTransform = ProjectionTransform(CGAffineTransform(translationX: size.width/2.0, y: size.height/2.0))
        
        return ProjectionTransform(transform3d).concatenating(affineTransform)
    }
}

// MARK: - Benefit Row Component
struct BenefitRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.gold)
                .frame(width: 12)
            
            Text(text)
                .font(.caption2)
                .foregroundColor(.white)
            
            Spacer()
        }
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

// MARK: - History Screen (Grid Layout with Modal Detail and Multiple Selection)
struct HistoryScreen: View {
    @EnvironmentObject var store: RoastStore
    
    // For modal presentation of selected roast
    @State private var selectedItem: RoastItem? = nil
    
    // New states for multi-select
    @State private var selectedIDs: Set<UUID> = []
    @State private var showDeleteAlert = false
    
    // Define grid columns
    private let columns: [GridItem] = Array(repeating: .init(.flexible(), spacing: 12), count: 3)
    
    // Color palette for borders based on index
    private let borderColors: [Color] = [
        .orange, .red, .yellow, .green, .purple, .blue, .pink, .mint, .indigo
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                if store.history.isEmpty {
                    ContentUnavailableView("No roasts yet", systemImage: "flame", description: Text("Cook one up on the Create tab."))
                        .padding()
                        .navigationTitle("🔥 Roast History")
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(Array(store.history.enumerated()), id: \.element.id) { idx, item in
                                HistoryGridCard(
                                    item: item,
                                    borderColor: borderColors[idx % borderColors.count],
                                    isSelected: selectedIDs.contains(item.id),
                                    onSelect: {
                                        if selectedIDs.contains(item.id) {
                                            selectedIDs.remove(item.id)
                                        } else {
                                            selectedIDs.insert(item.id)
                                        }
                                    }
                                )
                                .onTapGesture {
                                    if selectedIDs.isEmpty {
                                        selectedItem = item
                                    } else {
                                        if selectedIDs.contains(item.id) {
                                            selectedIDs.remove(item.id)
                                        } else {
                                            selectedIDs.insert(item.id)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(16)
                    }
                    .navigationTitle("🔥 Roast History")
                    .sheet(item: $selectedItem) { item in
                        RoastGridDetailOverlay(item: item)
                    }
                }
                // Overlay Delete Button (pinned, not scrolling)
                if !selectedIDs.isEmpty {
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: { showDeleteAlert = true }) {
                                Label("Delete (\(selectedIDs.count))", systemImage: "trash")
                                    .font(.headline.bold())
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 14)
                                    .background(Color.red.gradient.opacity(0.95))
                                    .foregroundColor(.white)
                                    .clipShape(Capsule())
                                    .shadow(color: .red.opacity(0.4), radius: 8, x: 0, y: 4)
                            }
                            Spacer()
                        }
                        .padding(.bottom, 24)
                    }
                    .transition(.move(edge: .bottom))
                    .zIndex(101)
                }
            }
        }
        .alert("Delete Selected?", isPresented: $showDeleteAlert, actions: {
            Button("Delete", role: .destructive) {
                withAnimation {
                    store.history.removeAll { selectedIDs.contains($0.id) }
                    selectedIDs.removeAll()
                }
            }
            Button("Cancel", role: .cancel) {}
        }, message: {
            Text("Are you sure you want to delete the selected roast(s)? This cannot be undone.")
        })
    }
}

// MARK: - History Grid Card (Updated for selection)
struct HistoryGridCard: View {
    let item: RoastItem
    let borderColor: Color
    let isSelected: Bool
    let onSelect: () -> Void
    
    private var daysSinceCreation: String {
        let daysAgo = Calendar.current.dateComponents([.day], from: item.date, to: Date()).day ?? 0
        return daysAgo == 0 ? "0" : "-\(daysAgo)"
    }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            ZStack(alignment: .topLeading) {
                if let data = item.imageJPEGData, let ui = UIImage(data: data) {
                    Image(uiImage: ui)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderColor.opacity(0.8), lineWidth: 3)
                        )
                        //.grayscale(isSelected ? 1 : 0)
                        .shadow(radius: 6)
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "photo")
                                .font(.largeTitle)
                                .foregroundColor(.gray)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(borderColor.opacity(0.8), lineWidth: 3)
                        )
                        .shadow(radius: 6)
                }
            }
            
            if isSelected {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.black.opacity(0.25))
                    .frame(width: 120, height: 120)
            }
        }
        .frame(width: 120, height: 120)
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .overlay {
            Button(action: onSelect) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16))
                    .foregroundColor(isSelected ? .green : .white.opacity(0.8))
            }
            .offset(x: -44, y: -44)
        }
        .jiggle(active: isSelected, speed: 2.6) 

    }
}



// MARK: - Roast Grid Detail Overlay
struct RoastGridDetailOverlay: View {
    @Environment(\.dismiss) var dismiss
    let item: RoastItem
    
    @State private var copyAllSuccess = false
    @State private var copySuccessIndex: Int? = nil
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("🔥 Roasts (\(item.texts.count))")
                    .font(.title3.bold())
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                if let data = item.imageJPEGData, let ui = UIImage(data: data) {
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
                        Text("\(item.theme.emoji) \(item.theme.rawValue)")
                    }
                    if !item.texts.isEmpty {
                        HStack {
                            Text("Date:").bold()
                            Text(item.date.formatted(date: .abbreviated, time: .shortened))
                        }
                    }
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
                .padding(.horizontal, 8)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(item.texts.indices, id: \.self) { idx in
                            roastCard(index: idx)
                        }
                    }
                    .padding(.horizontal, 12)
                }
                
                Button(action: {
                    let allText = item.texts.joined(separator: "\n\n")
                    UIPasteboard.general.string = allText
                    withAnimation {
                        copyAllSuccess = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            copyAllSuccess = false
                        }
                    }
                }) {
                    HStack {
                        Image(systemName: copyAllSuccess ? "checkmark.circle.fill" : "doc.on.doc")
                        Text(copyAllSuccess ? "Copied All!" : "Copy All Roasts")
                            .bold()
                    }
                    .foregroundColor(copyAllSuccess ? .green : .orange)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(copyAllSuccess ? Color.green.opacity(0.2) : Color.orange.opacity(0.2))
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 20)
            }
            .padding(16)
            .background(
                LinearGradient(colors: [.black.opacity(0.85), .black.opacity(0.95)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    @ViewBuilder
    func roastCard(index: Int) -> some View {
        let text = item.texts[index]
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



// MARK: - Single roast text row with flame icon, expand/collapse, and copy button
struct RoastTextRow: View {
    let index: Int
    let text: String
    let isExpanded: Bool
    let onTap: () -> Void
    
    @Binding var copySuccessIndex: Int?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Button(action: onTap) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(isExpanded ? .orange : .gray.opacity(0.7))
                        .imageScale(.medium)
                        .scaleEffect(isExpanded ? 1.2 : 1.0)
                        .animation(.spring(), value: isExpanded)
                        .accessibilityLabel("Toggle roast \(index+1)")
                }
                .buttonStyle(.plain)
                
                Text("Roast #\(index + 1)")
                    .font(.caption.bold())
                    .foregroundColor(isExpanded ? .orange : .white.opacity(0.85))
                
                Spacer()
                
                if isExpanded {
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
                            .font(.caption)
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
                }
            }
            
            if isExpanded {
                Text(text)
                    .font(.callout)
                    .foregroundColor(.white)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, 30)
                    .transition(.opacity.combined(with: .slide))
            }
        }
        .padding(8)
        .background(Color.white.opacity(isExpanded ? 0.12 : 0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - About Screen (Enhanced)
struct AboutScreen: View {
    
    private let privacyPolicyURL = URL(string: "https://showcreative.co.uk/privacy-policy.html")!
    private let termsOfServiceURL = URL(string: "https://showcreative.co.uk/terms-of-use.html")!
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                       
                     AnimatedFlameView()
                        .frame(height: 100)
                        
                        Text("RoastForge")
                            .font(.custom("NeueHaasDisplay-Bold", size: 42))
                        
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
                        VStack(alignment: .leading, spacing: 8) {
                            Text("RoastForge is designed for fun, friendly roasting between friends. We use AI to ensure content stays playful and never crosses into harassment or hate speech. Always get consent before roasting friends' photos, and remember - the best roasts come from love! 💕")
                                .font(.subheadline)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Link("Privacy Policy", destination: privacyPolicyURL)
                                    .font(.caption)
                                    .foregroundColor(.accentColor)
                                Link("Terms of Use", destination: termsOfServiceURL)
                                    .font(.caption)
                                    .foregroundColor(.accentColor)
                            }
                        }
                    }
                    
                    VStack(spacing: 8) {
                        Text(versionString)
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
    
    private var versionString: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    return "Version \(version) (\(build))"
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
    private let apiKey: String = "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"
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
                    .font(.custom("NeueHaasDisplay-Bold", size: 26))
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
 
 5. roastforge.subscription.weekly
    - Type: Auto-Renewable Subscription
    - Price: $0.99/week
    - Description: "RoastForge Pro Weekly - Unlimited roasts & premium features"
 
 6. roastforge.subscription.yearly
    - Type: Auto-Renewable Subscription
    - Price: $9.99/year
    - Description: "RoastForge Pro Yearly - Best value subscription"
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
    - Set up subscription groups for Pro subscription (weekly, yearly)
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

// MARK: - RoastSummonPhrases for loading overlay phrases
struct RoastSummonPhrases {
    static let all: [String] = [
        "Summoning devastating burns...",
        "Reputation demolition in progress...",
        "Igniting the roast furnace...",
        "Loading savage comebacks...",
        "Heating up the burn chamber...",
        "Forging the ultimate diss...",
        "Fueling the flame thrower...",
        "Lighting the fire of destruction...",
        "Crafting crispy comebacks...",
        "Melting egos with style...",
        "Brewing the perfect burn...",
        "Polishing the punchlines...",
        "Sharpening the sarcastic sword...",
        "Preparing the scorching sarcasm...",
        "Charging the zinger cannon...",
        "Lacing insults with wit...",
        "Heating the verbal stove...",
        "Baking the brutal bars...",
        "Mixing the perfect insult stew...",
        "Setting tongues ablaze...",
        "Roasting to perfection...",
        "Kindling the fiery wit...",
        "Loading the snark artillery...",
        "Firing up the jabs...",
        "Whipping up the savage sauce...",
        "Fanning the flames of folly...",
        "Cooking up catastrophic comebacks...",
        "Unleashing the zesty zingers...",
        "Spicing the roast recipe...",
        "Throwing shade with flare...",
        "Igniting verbal fireworks...",
        "Crafting crispy critiques...",
        "Charging the sass battery...",
        "Heating up the witty forge...",
        "Blazing the insult trail...",
        "Mixing sarcasm and spice...",
        "Sharpening the roast daggers...",
        "Cooking insults on high heat...",
        "Unleashing the snark storm...",
        "Charging the burn bazooka...",
        "Prepping fiery punchlines...",
        "Loadin’ the burn blaster...",
        "Heating up the roast engine...",
        "Baking burns with care...",
        "Setting the sarcasm meter high...",
        "Mixing verbal venom...",
        "Forging flames of funny...",
        "Firing sizzling shots...",
        "Polishing the witty blade...",
        "Lighting the roast rocket...",
        "Preparing playful punches...",
        "Cooking up a storm of burns...",
        "Spinning the spit of sarcasm...",
        "Stoking the fire of fun...",
        "Loading lexical lava...",
        "Firing up the quip cannon...",
        "Sharpening the insult lance...",
        "Brewing bitter banter...",
        "Charging the joke generator...",
        "Heating up the comeback kiln...",
        "Roasting with ruthless relish...",
        "Lighting the spicy fuse...",
        "Mixing the meme mortar...",
        "Crafting clever comebacks...",
        "Charging the flame forge...",
        "Firing the razor wit...",
        "Cooking with brutal honesty...",
        "Unleashing the insult inferno...",
        "Polishing the savage spear...",
        "Heating the humor hearth...",
        "Loadin’ the burn bazooka...",
        "Igniting the laugh launcher...",
        "Brewing the beast of burns...",
        "Sharpening the sarcastic spear...",
        "Preparing the witty whip...",
        "Firing the flame gun...",
        "Cooking the crispy comebacks...",
        "Mixing insult ingredients...",
        "Kindling the fiery fun...",
        "Loading the zinger zapper...",
        "Heating the humor furnace...",
        "Charging the jab generator...",
        "Polishing the punch tool...",
        "Igniting the roast reactor...",
        "Brewing bite-sized burns...",
        "Firing up the funny furnace...",
        "Sharpening the silly sword...",
        "Cooking the clever burns...",
        "Loading the sass cannon...",
        "Heating up hilarious hits...",
        "Preparing the roast rocket...",
        "Charging the humor harpoon...",
        "Fanning the flames of fun...",
        "Mixing hot takes...",
        "Igniting the insult incinerator...",
        "Crafting the cutting quip...",
        "Blazing the burn brigade...",
        "Preparing to roast and toast...",
        "Heating up the humor hub...",
        "Loading the laugh launcher...",
        "Sharpening the snark sword...",
        "Cooking up crispy comebacks...",
        "Firing the funny flamethrower..."
    ]
    
    static func random() -> String {
        all.randomElement() ?? "Summoning devastating burns..."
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



