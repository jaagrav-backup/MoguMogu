//
//  ComplimentGeneratorScreen.swift
//  MoguMogu
//
//  Created by Jaagrav Seal on 24/03/26.
//

import SwiftUI

#if canImport(FoundationModels)
import FoundationModels

// MARK: - Structured output for Apple Intelligence
@available(iOS 26.0, *)
@Generable
struct ComplimentSet {
    @Guide(description: "Exactly 4 heartfelt, genuine compliments about the partner")
    var compliments: [String]

    @Guide(description: "Exactly 4 playful, cute pickup lines for the partner")
    var pickupLines: [String]
}
#endif

// MARK: - Screen
struct ComplimentGeneratorScreen: View {
    @StateObject private var userDetails = UserDetails.load()
    @State private var dayContext: String = ""
    @State private var compliments: [String] = []
    @State private var pickupLines: [String] = []
    @State private var isGenerating: Bool = false
    @State private var generationError: String? = nil
    @FocusState private var isContextFocused: Bool

    private var partnerName: String {
        let n = userDetails.partnerName ?? ""
        return n.isEmpty ? "your partner" : n
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [.pink.opacity(0.08), .purple.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        promptCard

                        // Show spinner only before the first streamed item arrives
                        if isGenerating && compliments.isEmpty && pickupLines.isEmpty {
                            generatingView
                        }

                        if !compliments.isEmpty {
                            resultSection(
                                title: "💌 Compliments",
                                items: compliments,
                                accentColor: .pink
                            )
                        }

                        if !pickupLines.isEmpty {
                            resultSection(
                                title: "😏 Pickup Lines",
                                items: pickupLines,
                                accentColor: .purple
                            )
                        }

                        if let err = generationError {
                            Text(err)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .padding(.horizontal)
                        }
                    }
                    .padding()
                }
                .scrollDismissesKeyboard(.interactively)
            }
            .navigationTitle("AI Compliments ✨")
        }
    }

    // MARK: - Prompt card

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.pink.opacity(0.3), .purple.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text("💝")
                        .font(.title2)
                }
                .frame(width: 52, height: 52)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Hey there!")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("How was \(partnerName)'s day?")
                        .font(.title3.weight(.semibold))
                }
                Spacer()
            }

            TextField(
                "Tell me about their day… (optional)",
                text: $dayContext,
                axis: .vertical
            )
            .lineLimit(3, reservesSpace: false)
            .padding(12)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            .focused($isContextFocused)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { isContextFocused = false }
                        .fontWeight(.semibold)
                }
            }

            Button(action: handleGenerate) {
                HStack {
                    Spacer()
                    if isGenerating {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.85)
                    } else {
                        Image(systemName: "sparkles")
                        Text("Generate")
                            .fontWeight(.semibold)
                    }
                    Spacer()
                }
                .padding(.vertical, 12)
            }
            .buttonStyle(.glassProminent)
            .tint(.pink)
            .disabled(isGenerating)
        }
        .padding(16)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Generating view

    private var generatingView: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(.pink)
            Text("Thinking of something sweet…")
                .font(.callout)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Results section

    private func resultSection(title: String, items: [String], accentColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
                .padding(.horizontal, 4)

            VStack(spacing: 10) {
                ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 22, height: 22)
                            .background(accentColor, in: Circle())

                        Text(item)
                            .font(.callout)
                            .fixedSize(horizontal: false, vertical: true)

                        Spacer()
                    }
                    .padding(12)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    .transition(.asymmetric(
                        insertion: .opacity.combined(with: .move(edge: .bottom)),
                        removal: .opacity
                    ))
                }
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: items.count)
    }

    // MARK: - Generation

    private func handleGenerate() {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            Task { await generate() }
        }
        #endif
    }

    #if canImport(FoundationModels)
    @available(iOS 26.0, *)
    private func generate() async {
        isGenerating = true
        generationError = nil
        compliments = []
        pickupLines = []

        do {
            let session = LanguageModelSession(
                instructions: """
                You are a sweet, romantic assistant helping someone express love to their partner.
                Keep compliments genuine and heartfelt. Keep pickup lines playful and fun.
                Always respond with exactly 4 compliments and exactly 4 pickup lines.
                """
            )

            let contextNote = dayContext.trimmingCharacters(in: .whitespaces).isEmpty
                ? ""
                : " Context about their day: \(dayContext)."

            let prompt = """
            Generate exactly 4 heartfelt compliments and exactly 4 playful pickup lines \
            for someone's partner named \(partnerName).\(contextNote)
            """

            for try await partial in session.streamResponse(
                to: prompt,
                generating: ComplimentSet.self
            ) {
                compliments = partial.content.compliments ?? []
                pickupLines = partial.content.pickupLines ?? []
            }
        } catch {
            generationError = "Couldn't generate right now — please try again."
        }

        isGenerating = false
    }
    #endif
}

#Preview {
    ComplimentGeneratorScreen()
}
