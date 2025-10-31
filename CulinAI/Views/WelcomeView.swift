//
//  WelcomeView.swift
//  CulinAI
//
//  Created by Sai Vikshit Kode on 10/24/25.
//

import SwiftUI
import WebKit

struct PageInfo: Identifiable {
    let id: UUID = UUID()
    let title: String
    let text: String
    let gif: WebGif
    let width: CGFloat
    let height: CGFloat
}

struct WebGif: UIViewRepresentable {
    let url: URL
    
    func makeUIView(context: Context) -> WKWebView {
        let webview = WKWebView()
        webview.scrollView.isScrollEnabled = false
        webview.isUserInteractionEnabled = false
                webview.scrollView.isScrollEnabled = false
                webview.scrollView.bounces = false
                webview.scrollView.isUserInteractionEnabled = false
        webview.load(URLRequest(url: url))
        return webview
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}

let pages = [
    PageInfo(
        title: "Welcome to CulinAI",
        text: "Your only AI Recipe Generator",
        gif: WebGif(url: URL(string: "https://i0.wp.com/myprettybrowneats.com/wp-content/uploads/2018/03/patrick-eating-gif.gif?fit=300%2C170&ssl=1")!),width: 300, height: 170
    ),
    PageInfo(
        title: "Easy to use",
        text: "Your can generate professional recipes",
        gif: WebGif(url: URL(string: "https://i.chzbgr.com/full/5833825536/h7B926C41/thefuture")!),width: 340, height: 180
    ),
    PageInfo(
        title: "You are on your \n feet now",
        text: "Explore. Play. Eat.",
        gif: WebGif(url: URL(string: "https://i.pinimg.com/originals/dd/6b/bd/dd6bbdc05724fbf37719bd42be7ef7ec.gif")!),width: 300, height: 300
    )
]

struct WelcomeView: View {
    
    @Binding var isWelcomeShown: Bool
    
    var body: some View {
        VStack(spacing: 12){
            TabView{
                ForEach(pages){ page in
                    VStack {
                        Text(page.title)
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.black)
                        
                        Text(page.text).fontWeight(.medium).padding().multilineTextAlignment(.center)
                        
                        page.gif
                            .frame(width: page.width, height: page.height)
                    }
                }
            }
            .interactiveDismissDisabled()
                .tabViewStyle(.page).onAppear {
                    UIPageControl
                        .appearance().currentPageIndicatorTintColor = .purple
                    UIPageControl.appearance().pageIndicatorTintColor = .gray
                }
            
            
            Button {
                isWelcomeShown.toggle()
            } label: {
                Text("Let’s go!")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .frame(width: 310, height: 25)
                    .padding()
                    .foregroundStyle(.white)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.purple)
                    )
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
            
        }.background(
            LinearGradient(
                colors: [.purple.opacity(0.4), .orange.opacity(0.4)],
                startPoint: .top,
                endPoint: .bottom
            )
        )
.ignoresSafeArea()
    }
}

#Preview {
    WelcomeView(isWelcomeShown: .constant(true))
}
