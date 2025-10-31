//
//  HomeView.swift
//  CulinAI
//
//  Main recipe composition screen
//

import SwiftUI

struct HomeView: View {
    
    @Bindable var viewModel: RecipeViewModel
    @State private var showAbout = false
    @State private var showLibrary = false
    @State private var showToneInfo: RecipeTone? = nil
    @FocusState private var isTextFieldFocused: Bool
    @AppStorage("isWelcomeShown") private var isWelcomeShown: Bool = true
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: Theme.Spacing.lg) {
                        // Header
                        headerView
                        
                        // Error banner
                        if let error = viewModel.error {
                            ErrorBanner(message: error) {
                                viewModel.dismissError()
                            }
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }
                        
                        // Ingredients card
                        ingredientsCard
                        
                        // Options card
                        optionsCard
                        
                        // Generate button
                        PrimaryButton(
                            title: "Create Recipe",
                            action: { Task { await viewModel.generate() } },
                            isEnabled: viewModel.canGenerate,
                            isLoading: viewModel.isGenerating
                        )
                        
                        if viewModel.isGenerating {
                            loadingView
                        }
                    }
                    .padding(Theme.Spacing.md)
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationDestination(item: $viewModel.generatedRecipe) { recipe in
                ResultView(recipe: recipe, viewModel: viewModel)
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .sheet(isPresented: $showLibrary) {
                LibraryView(viewModel: .init(store: RecipeStore()))
            }
            .sheet(isPresented: $isWelcomeShown) {
                WelcomeView(isWelcomeShown: $isWelcomeShown)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        Haptics.light()
                        showLibrary = true
                    } label: {
                        Image(systemName: "book.fill")
                            .foregroundStyle(Theme.primaryAccent)
                    }
                    .accessibilityLabel("Recipe Library")
                }
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Haptics.light()
                        showAbout = true
                    } label: {
                        Image(systemName: "info.circle.fill")
                            .foregroundStyle(Theme.primaryAccent)
                    }
                    .accessibilityLabel("About CulinAI")
                }
            }
        }
    }
    
    
    private var headerView: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Text("CulinAI")
                .font(Theme.Typography.largeTitle)
                .foregroundStyle(
                    LinearGradient(
                        colors: [Theme.primaryAccent, Theme.secondaryAccent],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            
            Text("Your on-device culinary assistant")
                .font(Theme.Typography.callout)
                .foregroundStyle(.secondary)
        }
        .padding(.top, Theme.Spacing.md)
    }
    
    private var ingredientsCard: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack {
                    Text("Ingredients")
                        .font(Theme.Typography.headline)
                    Spacer()
                    Text("\(viewModel.characterCount)")
                        .font(Theme.Typography.caption)
                        .foregroundStyle(.tertiary)
                }
                
                TextField(
                    "e.g., chicken, rice, broccoli, soy sauce",
                    text: $viewModel.rawText,
                    axis: .vertical
                )
                .autocorrectionDisabled()
                .focused($isTextFieldFocused)
                .textFieldStyle(.plain)
                .font(Theme.Typography.body)
                .lineLimit(5...10)
                .padding(Theme.Spacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                        .fill(Color(.systemBackground).opacity(0.7))
                )
                    .accessibilityLabel("Ingredients text field")
                    .accessibilityHint("Enter your ingredients separated by commas").toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button("Done") {
                                isTextFieldFocused = false
                            }.buttonStyle(.borderedProminent).tint(.green)
                        }
                    }
            }
        }
    }
    
    private var optionsCard: some View {
            VStack(spacing: Theme.Spacing.md) {
                // Servings
                HStack {
                    Text("Servings")
                        .font(Theme.Typography.headline)
                    
                    Spacer()
                    
                    Stepper(
                        value: $viewModel.servings,
                        in: 1...12
                    ) {
                        Text("\(viewModel.servings)")
                            .font(Theme.Typography.body.monospacedDigit())
                            .foregroundStyle(Theme.primaryAccent)
                            .frame(minWidth: 30, alignment: .trailing)
                    }
                    .accessibilityLabel("Servings: \(viewModel.servings)")
                }
                
                Divider()
                
                // Tone
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Tone")
                        .font(Theme.Typography.headline)
                    
                    VStack(spacing: 8) {
                        ForEach(RecipeTone.allCases, id: \.self) { tone in
                            HStack(spacing: 8) {
                                Button {
                                    Haptics.selection()
                                    viewModel.tone = tone
                                } label: {
                                    HStack {
                                        Text(tone.rawValue)
                                            .font(Theme.Typography.callout)
                                            .foregroundStyle(viewModel.tone == tone ? .white : Theme.primaryAccent)
                                        Spacer()
                                    }.frame(maxWidth: .infinity)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(viewModel.tone == tone ? Theme.primaryAccent : Color.clear)
                                    ).contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                
                                Button {
                                    Haptics.light()
                                    showToneInfo = tone
                                } label: {
                                    Image(systemName: "info.circle.fill")
                                        .font(.callout)
                                        .foregroundStyle(Theme.primaryAccent.opacity(0.8))
                                }
                                .popover(isPresented: Binding(
                                    get: { showToneInfo == tone },
                                    set: { if !$0 { showToneInfo = nil } }
                                )) {
                                    ToneInfoView(tone: tone)
                                        .presentationCompactAdaptation(.popover)
                                }
                                .accessibilityLabel("Info about \(tone.rawValue) tone")
                            }
                        }
                    }
                    .accessibilityLabel("Recipe tone")
                }
            }.padding()
        
    }
    
    private var loadingView: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ProgressView()
                .tint(Theme.primaryAccent)
            Text("Crafting your recipe on-device…")
                .font(Theme.Typography.callout)
                .foregroundStyle(.secondary)
        }
        .padding(Theme.Spacing.lg)
    }
}

extension Bundle {
    var appVersion: String {
        if let version = infoDictionary?["CFBundleShortVersionString"] as? String,
           let build = infoDictionary?["CFBundleVersion"] as? String {
            return "\(version) (\(build))"
        }
        return "Unknown"
    }
}

struct AboutView: View {
    
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background
                    .ignoresSafeArea()
                
                ScrollView{
                    VStack(spacing: Theme.Spacing.lg) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Theme.primaryAccent, Theme.secondaryAccent],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .padding(.top, Theme.Spacing.md)
                        
                        VStack(spacing: Theme.Spacing.sm) {
                            Text("CulinAI")
                                .font(Theme.Typography.largeTitle)
                            
                            Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")")
                                .font(Theme.Typography.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                            InfoRow(
                                icon: "lock.shield.fill",
                                title: "Privacy First",
                                description: "All recipe generation happens entirely on your device. Your ingredients and recipes never leave your iPhone."
                            )
                            
                            Divider()
                            
                            InfoRow(
                                icon: "bolt.fill",
                                title: "Instant Results",
                                description: "Powered by Apple's on-device Foundation Models for fast, private recipe generation."
                            )
                            
                            Divider()
                            
                            InfoRow(
                                icon: "heart.fill",
                                title: "Simple & Focused",
                                description: "No accounts, no ads, no distractions. Just ingredients to recipes."
                            )
                        }.padding()
                        
                        Spacer()
                        
                        HStack{
                            Text("Important Note").font(.system(size: 12))
                            Image(systemName: "exclamationmark.circle")
                                .font(.system(size: 14))
                                .foregroundStyle(.secondary)
                        }
                        Text("CulinAI uses Apple's private on-device language models to transform your ingredients into delicious recipes. Everything stays on your device. But it can make mistakes. User advisory is recommended.").font(.system(size: 12))
                            .font(Theme.Typography.callout)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, Theme.Spacing.lg)
                    }
                    .padding(Theme.Spacing.md)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.primaryAccent)
                }
            }
        }
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(Theme.primaryAccent)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.Typography.headline)
                Text(description)
                    .font(Theme.Typography.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}


struct ToneInfoView: View {
    let tone: RecipeTone
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: 8) {
                Image(systemName: toneIcon)
                    .font(.title3)
                    .foregroundStyle(Theme.primaryAccent)
                Text(tone.rawValue)
                    .font(Theme.Typography.headline)
            }
            
            Text(toneDescription)
                .font(Theme.Typography.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(nil)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 6) {
                Text("Best for:")
                    .font(Theme.Typography.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(targetAudience)
                    .font(Theme.Typography.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(nil)
            }
        }
        .padding(Theme.Spacing.md)
        .frame(width: 300)
    }
    
    private var toneIcon: String {
        switch tone {
        case .simple:
            return "house.fill"
        case .professional:
            return "star.fill"
        case .cheerful:
            return "face.smiling.fill"
        }
    }
    
    private var toneDescription: String {
        switch tone {
        case .simple:
            return "Uses clear, beginner-friendly language with straightforward instructions. Perfect for everyday cooking."
        case .professional:
            return "Uses culinary terminology and precise techniques. Detailed instructions for those who want to refine their skills."
        case .cheerful:
            return "Uses encouraging, friendly language with a warm, supportive tone. Makes cooking fun and approachable!"
        }
    }
    
    private var targetAudience: String {
        switch tone {
        case .simple:
            return "Home cooks, beginners, busy families, or anyone wanting quick, no-fuss recipes"
        case .professional:
            return "Cooking enthusiasts, aspiring chefs, or those looking to learn proper culinary techniques"
        case .cheerful:
            return "Anyone who enjoys a positive, uplifting cooking experience or cooking with kids"
        }
    }
}

#Preview {
    HomeView(viewModel: RecipeViewModel(
        generator: AIRecipeGenerator(),
        store: RecipeStore()
    ))
}

