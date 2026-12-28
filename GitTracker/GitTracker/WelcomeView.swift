//
//  WelcomeView.swift
//  GitTracker
//
//  Created by Zach Chase on 09/10/2026.
//

// IMPORTS
import SwiftUI
import WidgetKit


// WELCOME
// -------------------------------------
struct WelcomeView: View {
    
    // AUTHENTICATION STATE BINDING
    @Binding var isAuthenticated: Bool
    
    // GITHUB CONTRIBUTIONS COUNT__temp
    let totalContributions: Int?
    
    // DISCONNECT STATUS
    @State private var disconnectMessage = ""
    
    // WELCOME SCREEN
    var body: some View {
        NavigationStack {
            welcomeContent
                #if os(iOS)
                .phoneContent()
                #endif
        }
        #if os(macOS)
        .frame(minWidth: 320, minHeight: 360)
        #endif
    }

    private var welcomeContent: some View {
        VStack(spacing: 20) {
            Image("ContributionLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 88, height: 88)
                .accessibilityHidden(true)

            // WELCOME TITLE
            Text("Welcome to GitTracker")
                .font(.title2)
                .bold()
            
            // CONNECTION STATUS
            Text("Connected to GitHub")
            
            // GITHUB CONTRIBUTIONS DISPLAY__Temp
            Text("Total Contributions: \(totalContributions.map(String.init) ?? "—")")
                .font(.headline)
            
            NavigationLink("Themes") {
                ThemesView()
            }
            .buttonStyle(.bordered)

            // DISCONNECT BUTTON
            Button("Disconnect") {
                
                // DELETE TOKEN FROM KEYCHAIN
                let deleted = KeychainHelper.deleteToken()
                
                // CHECK DELETED RESULT
                if deleted {
                    ContributionSnapshot.resetSession()
                    WidgetCenter.shared.reloadTimelines(ofKind: "GitTrackerWidget")
                    isAuthenticated = false
                } else {
                    disconnectMessage = "Unable to disconnect from GitHub."
                }
                
            }
            
            // DISCONNECT FEEDBACK
            #if os(iOS)
            if !disconnectMessage.isEmpty {
                Text(disconnectMessage)
            }
            #else
            Text(disconnectMessage)
            #endif
            
        }
        .padding()
    }
    
    
}

#Preview {
    WelcomeView(
        isAuthenticated: .constant(true),
        // Temp
        totalContributions: 426
    )
}
