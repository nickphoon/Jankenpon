//
//  ContentView.swift
//  Jankenpon
//
//  Created by Nicholas Phoon on 8/6/26.
//

import SwiftUI

struct ContentView: View {
    @State private var possibleMoves = ["rock", "paper", "scissors"]
    @State private var winMap = ["rock": "scissors", "scissors": "paper", "paper": "rock"]
    @State private var score = 0
    @State private var systemMove: String = ""
    @State private var playerMove: String = ""
    @State private var systemPrompt: Bool = false
    @State private var scenario = ["Win", "Lose"]
    @State private var scenarioChosen = "Win"
    @State private var questionNumber = 1
    @State private var playerPicked = false
    @State private var alertTitle = "You won"
    
    var progress: Double { return Double(questionNumber) / 10 }
    
    var body: some View {
        
        NavigationStack {
            ZStack{
                
                LinearGradient(gradient: Gradient(
                    colors: [
                        Color(red: 74 / 255.0, green: 159 / 255.0, blue: 70 / 255.0),
                        Color(red: 106 / 255.0, green: 163 / 255.0, blue: 103 / 255.0)
                    ]), startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                
                VStack {
                    
                    Text("JanKenPon").titleStyle()
                    
                    Picker("Scenario", selection: $scenarioChosen) {
                        ForEach(scenario, id: \.self) {
                            scenario in
                            Text(scenario)
                        }
                    }.pickerStyle(.segmented)
                        .padding(.bottom, 20)
                    
                    var system = scenarioChosen == "Win" ? "beats" : "loses to"
                    Group{ Text("Pick the move that ") + Text(system).bold() + Text(" the system")}
                        .font(.title2)
                        .padding(.bottom, 20)

                    HStack{
                        Text("Score: \(score) / 10")
                            .pillCardStyle()
                        Spacer()
                        Text("Round: \(questionNumber) / 10")
                            .pillCardStyle()
                    }
                  
                    
                    HStack {
                        ForEach(possibleMoves, id: \.self) {
                            move in
                            Button(action: {
                                playerMove = move
                                print("player move: \(playerMove)")
                                print("system move: \(systemMove)")
                                decideWinner(scenarioChosen)
                                
                                
                            }) {
                                Image(move)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxWidth: 100, maxHeight: 100)
                                
                            }
                            .alert("\(alertTitle)", isPresented: $playerPicked){
                                Button("Continue", role: .confirm){
                                    advanceGame()
                                }
                            } message: {
                                Text("System picked: \(systemMove)")
                            }
                            
                        }
                    }.padding(.bottom, 20)
                    
                    HStack {
                        Text("Progress")
                        Spacer()
                        Text("\(questionNumber) / 10")
                    }
                    ProgressView(value: progress)
                        .tint(.red.opacity(0.6))
                }
                .padding()
                
            }
            
        }
        
        
        .onAppear(){
            resetMove()
        }
        
        .alert("End of game", isPresented: $systemPrompt){
            Button("Restart", role: .confirm){
                restartGame()
            }
            
        } message: {
            Text("You scored a total of \(score) / 10 points! Click restart to play again.")
        }
  }
    
    func advanceGame() {
        if questionNumber >= 10 {
            systemPrompt = true
        } else {
            questionNumber += 1
            resetMove()
        }
    }
    
    func restartGame() {
        systemMove = possibleMoves.randomElement() ?? "rock"
        score = 0
        questionNumber = 1
        scenarioChosen = "Win"
    }
    func resetMove() {
        systemMove = possibleMoves.randomElement() ?? "rock"
        playerMove = ""
    }
    
    func decideWinner(_ scenario: String) {
        if systemMove == playerMove {
            alertTitle = "It's a Draw!"
            
        } else if scenario == "Win" {
           
            if winMap[playerMove] == systemMove {
                score += 1
                alertTitle = "Correct!"
            } else {
                alertTitle = "Wrong!"
            }
        } else if scenario == "Lose" {
            
            if winMap[systemMove] == playerMove {
                score += 1
                alertTitle = "Correct!"
            } else {
                alertTitle = "Wrong!"
            }
        }
        
        playerPicked = true
    }
}

struct Title: ViewModifier {
    func body(content: Content) -> some View {
        content
            .font(.largeTitle)
            .foregroundStyle(.red.opacity(0.7))
            .bold()
            .foregroundColor(.primary)
        
    }
}

extension View {
    func titleStyle() -> some View {
        modifier(Title())
    }
}

extension Text{
    func pillCardStyle() -> some View {
        self
            .foregroundColor(.white)
            .font(.title2)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Color(red: 0 , green: 76 / 255.0, blue: 38 / 255.0))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.2), lineWidth: 0.5))
            .padding(.bottom, 20)
    }
}

#Preview {
    ContentView()
}
