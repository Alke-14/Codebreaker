//
//  ContentView.swift
//  Codebreaker
//
//  Created by Kevin Hernandez Garcia on 4/15/26.
//

import SwiftUI

struct CodebreakerGame: View {
    @State private var secretCode: [Int] = []
    @State private var currentGuess: String = ""
    @State private var attempts: [(guess: String, exact: Int, partial: Int)] = []
    @State private var gameOver = false
    @State private var gameWon = false
    
    private let maxAttempts = 8
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Guess History
                ScrollViewReader { proxy in
                    List(attempts.indices, id: \.self) { index in
                        let attempt = attempts[index]
                        HStack {
                            Text("Attempt \(index + 1):")
                                .fontWeight(.bold)
                            Text(attempt.guess)
                                .font(.system(.body, design: .monospaced))
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Exact: \(attempt.exact)")
                                    .foregroundColor(.green)
                                Text("Partial: \(attempt.partial)")
                                    .foregroundColor(.orange)
                            }
                            .font(.caption)
                        }
                    }
                }
                
                VStack {
                    TextField("Enter 3 digits", text: $currentGuess)
                        .keyboardType(.numberPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .multilineTextAlignment(.center)
                        .font(.title)
                        .disabled(gameOver)
                        .onChange(of: currentGuess) { newValue in
                            // Limit input to 3 digits
                            if newValue.count > 3 {
                                currentGuess = String(newValue.prefix(3))
                            }
                        }
                    
                    Button(action: submitGuess) {
                        Text("Submit Guess")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(currentGuess.count == 3 ? Color.blue : Color.gray)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .disabled(currentGuess.count != 3 || gameOver)
                }
                .padding()
            }
            .navigationTitle("Codebreaker")
            .onAppear(perform: startNewGame)
            .alert(isPresented: $gameOver) {
                Alert(
                    title: Text(gameWon ? "You Won!" : "Game Over"),
                    message: Text(gameWon ? "Guessed in \(attempts.count) tries." : "The code was \(secretCode.map(String.init).joined())."),
                    dismissButton: .default(Text("Play Again"), action: startNewGame)
                )
            }
        }
    }
    
    // MARK: - Game Logic
    
    func startNewGame() {
        secretCode = (0..<3).map { _ in Int.random(in: 0...9) }
        attempts = []
        currentGuess = ""
        gameOver = false
        gameWon = false
    }
    
    func submitGuess() {
        let guessDigits = currentGuess.compactMap { Int(String($0)) }
        guard guessDigits.count == 3 else { return }
        
        let feedback = calculateFeedback(guess: guessDigits, secret: secretCode)
        attempts.append((currentGuess, feedback.exact, feedback.partial))
        
        if feedback.exact == 3 {
            gameWon = true
            gameOver = true
        } else if attempts.count >= maxAttempts {
            gameOver = true
        }
        
        currentGuess = ""
    }
    
    func calculateFeedback(guess: [Int], secret: [Int]) -> (exact: Int, partial: Int) {
        var exact = 0
        var partial = 0
        
        // Use flags to keep track of matched indices to avoid double-counting
        var secretMatched = [false, false, false]
        var guessMatched = [false, false, false]
        
        // First pass: Find exact matches
        for i in 0..<3 {
            if guess[i] == secret[i] {
                exact += 1
                secretMatched[i] = true
                guessMatched[i] = true
            }
        }
        
        // Second pass: Find partial matches
        for i in 0..<3 {
            if !guessMatched[i] { // Only check digits not already used for an exact match
                for j in 0..<3 {
                    if !secretMatched[j] && guess[i] == secret[j] {
                        partial += 1
                        secretMatched[j] = true
                        break
                    }
                }
            }
        }
        
        return (exact, partial)
    }
}

#Preview {
    CodebreakerGame()
}
