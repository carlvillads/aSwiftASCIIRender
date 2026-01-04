//
//  ContentView.swift
//  asciiRender
//
//  Created by Carl Villads Priisholm on 03/01/2026.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var modelURL: URL?
    @State private var isImporterPresented: Bool = false
    @State private var accessedURL: URL?
    
    var body: some View {
        VStack(spacing: 0) {
            SceneViewContainer(modelURL: modelURL)
                .frame(minWidth: 800, minHeight: 600)
            
            HStack {
                Spacer()
                
                Button(action: {
                    isImporterPresented = true
                }) {
                    Label("Load 3D model", systemImage: "cube.transparent")
                }
            }
            .padding()
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .fileImporter(
            isPresented: $isImporterPresented,
            allowedContentTypes: [.usdz, .threeDContent],
            allowsMultipleSelection: false
        ) { result in
            switch result {
            case .success(let urls):
                guard let url = urls.first else { return }
                
                if let previous = accessedURL {
                    previous.stopAccessingSecurityScopedResource()
                }
                
                if url.startAccessingSecurityScopedResource() {
                    accessedURL = url
                }
                
                self.modelURL = url
                
            case .failure(let error):
                print("Error loading file: \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    ContentView()
}
