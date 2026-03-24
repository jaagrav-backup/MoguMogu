//
//  AboutMeScreen.swift
//  MoguMogu
//
//  Created by Jaagrav Seal on 24/03/26.
//

import SwiftUI
import WidgetKit

struct AboutMeScreen: View {
    // Load existing values from UserDefaults on first appearance
    @StateObject private var userDetails = UserDetails.load()

    @State private var showSavedToast: Bool = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .top) {
                LinearGradient(colors: [Color(.systemPink).opacity(0.15), Color(.systemTeal).opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .ignoresSafeArea()

                Form {
                    Section {
                        HStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(Color.pink.opacity(0.25))
                                    .frame(width: 72, height: 72)
                                    .overlay(
                                        Circle()
                                            .strokeBorder(Color.pink.opacity(0.6), lineWidth: 2)
                                    )
                                Text("💖")
                                    .font(.system(size: 36))
                            }
                            VStack(alignment: .leading, spacing: 6) {
                                TextField("Your name", text: $userDetails.name)
                                    .font(.title3.weight(.semibold))
                                Text("Tell us a bit about yourself!")
                                    .font(.callout)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .listRowBackground(Color.clear)
                    }

                    Section("Details") {
                        DatePicker("When were you born?", selection: $userDetails.birthday, displayedComponents: .date)
                        DatePicker("When was your first date?", selection: $userDetails.firstDate, displayedComponents: .date)
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Mogu Mogu 💖")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: saveProfile) {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(.pink)
                }
            }
            .toast(isPresented: $showSavedToast) {
                HStack(spacing: 8) {
                    Image(systemName: "checkmark.heart.fill")
                    Text("Saved! Looking adorable 💖")
                        .font(.callout)
                        .bold()
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .cornerRadius(24)
                .glassEffect(.clear)
            }
        }
    }

    // MARK: - Actions

    private func saveProfile() {
        userDetails.save()
        WidgetCenter.shared.reloadAllTimelines()
        withAnimation(.spring(duration: 0.4)) { showSavedToast = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.spring(duration: 0.35)) { showSavedToast = false }
        }
    }

    private func clearProfile() {
        userDetails.clear()
    }
}

// MARK: - Cute Toast ViewModifier
private struct ToastModifier<ToastContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let content: () -> ToastContent

    func body(content base: Content) -> some View {
        ZStack(alignment: .top) {
            base
            if isPresented {
                self.content()
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .zIndex(1)
                    .padding(.top, 8)
            }
        }
    }
}

private extension View {
    func toast<ToastContent: View>(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> ToastContent) -> some View {
        modifier(ToastModifier(isPresented: isPresented, content: content))
    }
}

#Preview {
    AboutMeScreen()
}
