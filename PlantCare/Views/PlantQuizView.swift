import SwiftUI

private struct PlantQuizQuestion: Identifiable {
    let id = UUID()
    let question: String
    let answers: [String]
    let correctAnswer: String
    let explanation: String
}

private struct PlantQuiz: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color
    let questions: [PlantQuizQuestion]

    static let sampleQuizzes = [
        PlantQuiz(
            title: "Pflege-Basics",
            subtitle: "Wasser, Licht und Jahreszeiten",
            icon: "leaf.fill",
            accent: Color("HTWGreen"),
            questions: [
                PlantQuizQuestion(
                    question: "Woran erkennst du am sichersten, dass deine Pflanze Wasser braucht?",
                    answers: ["Die Blätter sind grün", "Die obere Erde ist trocken", "Es ist Sonntag"],
                    correctAnswer: "Die obere Erde ist trocken",
                    explanation: "Die obere Erdschicht zeigt dir besser als ein fester Wochentag, ob deine Pflanze gerade Wasser braucht."
                ),
                PlantQuizQuestion(
                    question: "Was solltest du nach dem Gießen aus dem Übertopf entfernen?",
                    answers: ["Stehendes Wasser", "Alle Blätter", "Die oberste Erdschicht"],
                    correctAnswer: "Stehendes Wasser",
                    explanation: "Stehendes Wasser kann die Wurzeln dauerhaft nass halten und dadurch Wurzelfäule begünstigen."
                ),
                PlantQuizQuestion(
                    question: "Wann wachsen viele Zimmerpflanzen langsamer?",
                    answers: ["Im Winter", "Direkt nach jedem Gießen", "Nur bei Regen"],
                    correctAnswer: "Im Winter",
                    explanation: "Im Winter bekommen viele Zimmerpflanzen weniger Licht und brauchen deshalb oft weniger Wasser und Dünger."
                )
            ]
        ),
        PlantQuiz(
            title: "Häufige Fehler",
            subtitle: "Typische Probleme schnell erkennen",
            icon: "exclamationmark.triangle.fill",
            accent: Color("HTWOrange"),
            questions: [
                PlantQuizQuestion(
                    question: "Was ist ein häufiges Zeichen für Überwässerung?",
                    answers: ["Gelbe, weiche Blätter", "Neue kräftige Triebe", "Trockene Erde nach Wochen"],
                    correctAnswer: "Gelbe, weiche Blätter",
                    explanation: "Gelbe, weiche Blätter und muffige Erde können darauf hindeuten, dass die Wurzeln zu nass stehen."
                ),
                PlantQuizQuestion(
                    question: "Was passiert oft bei zu wenig Licht?",
                    answers: ["Lange, dünne Triebe", "Sofort mehr Blüten", "Die Erde wird automatisch trocken"],
                    correctAnswer: "Lange, dünne Triebe",
                    explanation: "Bei Lichtmangel strecken sich Pflanzen oft stark zum Fenster und bilden schwächere Triebe."
                ),
                PlantQuizQuestion(
                    question: "Warum ist zu viel Dünger problematisch?",
                    answers: ["Er kann Wurzeln belasten", "Er ersetzt Licht", "Er macht Erde luftiger"],
                    correctAnswer: "Er kann Wurzeln belasten",
                    explanation: "Zu viel Dünger kann Salze in der Erde anreichern und die Wurzeln stressen."
                )
            ]
        ),
        PlantQuiz(
            title: "Nachhaltig pflegen",
            subtitle: "Ressourcen sparen und Pflanzen vermehren",
            icon: "arrow.3.trianglepath",
            accent: .blue,
            questions: [
                PlantQuizQuestion(
                    question: "Wann verdunstet beim Gießen meist weniger Wasser?",
                    answers: ["Morgens oder abends", "In der Mittagssonne", "Direkt neben der Heizung"],
                    correctAnswer: "Morgens oder abends",
                    explanation: "Morgens oder abends ist es oft kühler, dadurch bleibt mehr Wasser für die Pflanze verfügbar."
                ),
                PlantQuizQuestion(
                    question: "Was spart Geld, Verpackung und Transportwege?",
                    answers: ["Ableger ziehen", "Jede Woche neu kaufen", "Pflanzen dunkel stellen"],
                    correctAnswer: "Ableger ziehen",
                    explanation: "Viele Zimmerpflanzen lassen sich über Stecklinge oder Ableger vermehren."
                ),
                PlantQuizQuestion(
                    question: "Was ist bei alter Erde sinnvoll?",
                    answers: ["Wurzelreste entfernen und auflockern", "Immer nass lagern", "Mit Schädlingen wiederverwenden"],
                    correctAnswer: "Wurzelreste entfernen und auflockern",
                    explanation: "Alte Erde kann oft wieder genutzt werden, wenn sie sauber, locker und mit frischer Struktur verbessert ist."
                )
            ]
        )
    ]
}

struct PlantQuizView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedQuiz: PlantQuiz?
    @State private var currentQuestionIndex = 0
    @State private var score = 0
    @State private var selectedAnswer: String?
    @State private var isFinished = false

    private var questions: [PlantQuizQuestion] {
        selectedQuiz?.questions ?? []
    }

    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()

            if selectedQuiz == nil {
                quizSelection
            } else if isFinished {
                quizResult
            } else {
                quizQuestion
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .contentShape(Rectangle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 16)
                .onEnded { value in
                    guard value.startLocation.x < 70,
                          value.translation.width > 80,
                          abs(value.translation.height) < 70 else { return }
                    handleBack()
                }
        )
    }

    private var quizSelection: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                quizHeader

                Text("Wähle ein Quiz")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .padding(.top, 8)

                Text("Spiele ein Thema erneut oder starte danach direkt ein anderes Quiz.")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
                    .fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 12) {
                    ForEach(PlantQuiz.sampleQuizzes) { quiz in
                        Button {
                            startQuiz(quiz)
                        } label: {
                            PlantQuizSelectionCard(quiz: quiz)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 22)
            .padding(.top, 54)
            .padding(.bottom, 36)
        }
    }

    private var quizQuestion: some View {
        VStack(alignment: .leading, spacing: 18) {
            quizHeader

            Text(selectedQuiz?.title.uppercased() ?? "PFLANZEN-QUIZ")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(selectedQuiz?.accent ?? Color("HTWGreen"))
                .padding(.top, 12)

            let question = questions[currentQuestionIndex]

            Text(question.question)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(Color("DarkGreen"))
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 12) {
                ForEach(question.answers, id: \.self) { answer in
                    Button {
                        selectAnswer(answer)
                    } label: {
                        HStack(spacing: 10) {
                            Text(answer)
                                .frame(maxWidth: .infinity, alignment: .leading)

                            if let icon = answerIcon(for: answer, in: question) {
                                Image(systemName: icon)
                            }
                        }
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(answerForegroundColor(for: answer, in: question))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(answerBackgroundColor(for: answer, in: question))
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .disabled(selectedAnswer != nil)
                }
            }

            if let selectedAnswer {
                quizExplanation(for: question, selectedAnswer: selectedAnswer)
                nextQuestionButton
            }

            Spacer()
        }
        .padding(.horizontal, 22)
        .padding(.top, 54)
        .padding(.bottom, 36)
    }

    private func quizExplanation(for question: PlantQuizQuestion, selectedAnswer: String) -> some View {
        let isCorrect = selectedAnswer == question.correctAnswer

        return VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                Text(isCorrect ? "Richtig" : "Leider falsch")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(isCorrect ? Color("HTWGreen") : .red.opacity(0.78))

            Text(question.explanation)
                .font(.system(size: 14, weight: .semibold))
                .lineSpacing(3)
                .foregroundColor(Color("DarkGreen").opacity(0.68))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private var nextQuestionButton: some View {
        Button {
            advanceQuiz()
        } label: {
            HStack {
                Text(currentQuestionIndex == questions.count - 1 ? "Ergebnis anzeigen" : "Weiter")
                Image(systemName: "arrow.right")
            }
            .font(.system(size: 15, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(selectedQuiz?.accent ?? Color("HTWGreen"))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private func answerBackgroundColor(for answer: String, in question: PlantQuizQuestion) -> Color {
        guard let selectedAnswer else { return Color("DarkGreen").opacity(0.06) }

        if answer == question.correctAnswer {
            return Color("HTWGreen").opacity(0.18)
        }

        if answer == selectedAnswer {
            return Color.red.opacity(0.14)
        }

        return Color("DarkGreen").opacity(0.06)
    }

    private func answerForegroundColor(for answer: String, in question: PlantQuizQuestion) -> Color {
        guard let selectedAnswer else { return Color("DarkGreen") }

        if answer == question.correctAnswer {
            return Color("HTWGreen")
        }

        if answer == selectedAnswer {
            return .red.opacity(0.82)
        }

        return Color("DarkGreen").opacity(0.46)
    }

    private func answerIcon(for answer: String, in question: PlantQuizQuestion) -> String? {
        guard let selectedAnswer else { return nil }

        if answer == question.correctAnswer {
            return "checkmark.circle.fill"
        }

        if answer == selectedAnswer {
            return "xmark.circle.fill"
        }

        return nil
    }

    private var quizHeader: some View {
        HStack {
            Button {
                handleBack()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))
                    .frame(width: 42, height: 42)
                    .background(Color.white.opacity(0.82))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            if selectedQuiz != nil {
                Text("\(currentQuestionIndex + 1)/\(questions.count)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color("DarkGreen").opacity(0.62))
            }
        }
    }

    private var quizResult: some View {
        VStack(spacing: 18) {
            Spacer()

            Image(systemName: selectedQuiz?.icon ?? "sprout.fill")
                .font(.system(size: 46, weight: .bold))
                .foregroundColor(selectedQuiz?.accent ?? Color("HTWGreen"))

            Text("\(score) / \(questions.count)")
                .font(.system(size: 34, weight: .bold))
                .foregroundColor(Color("DarkGreen"))

            Text(resultText)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(Color("DarkGreen").opacity(0.62))
                .multilineTextAlignment(.center)

            Button("Nochmal spielen") {
                restartQuiz()
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(Color("DarkGreen"))
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
            .clipShape(Capsule())
            .padding(.top, 8)

            Button("Anderes Quiz spielen") {
                showQuizSelection()
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundColor(.white)
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(selectedQuiz?.accent ?? Color("HTWGreen"))
            .clipShape(Capsule())

            Button("Zurück zum Entdecken") {
                dismiss()
            }
            .font(.system(size: 14, weight: .semibold))
            .foregroundColor(Color("DarkGreen").opacity(0.7))

            Spacer()
        }
        .padding(.horizontal, 30)
    }

    private var resultText: String {
        score == questions.count ? "Sehr gut - du kennst dich mit diesem Thema richtig gut aus." : "Gut gemacht - du kannst dieses Thema wiederholen oder ein anderes Quiz ausprobieren."
    }

    private func selectAnswer(_ answer: String) {
        guard selectedAnswer == nil,
              !questions.isEmpty else { return }

        selectedAnswer = answer
        if answer == questions[currentQuestionIndex].correctAnswer {
            score += 1
        }
    }

    private func advanceQuiz() {
        if currentQuestionIndex == questions.count - 1 {
            isFinished = true
        } else {
            currentQuestionIndex += 1
            selectedAnswer = nil
        }
    }

    private func startQuiz(_ quiz: PlantQuiz) {
        selectedQuiz = quiz
        restartQuiz()
    }

    private func restartQuiz() {
        currentQuestionIndex = 0
        score = 0
        selectedAnswer = nil
        isFinished = false
    }

    private func showQuizSelection() {
        selectedQuiz = nil
        restartQuiz()
    }

    private func handleBack() {
        if selectedQuiz == nil {
            dismiss()
        } else {
            showQuizSelection()
        }
    }
}

private struct PlantQuizSelectionCard: View {
    let quiz: PlantQuiz

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: quiz.icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 46, height: 46)
                .background(quiz.accent)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(quiz.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Color("DarkGreen"))

                Text(quiz.subtitle)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color("DarkGreen").opacity(0.58))

                Text("\(quiz.questions.count) Fragen")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(quiz.accent)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(Color("DarkGreen").opacity(0.42))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .shadow(color: Color("DarkGreen").opacity(0.06), radius: 10, x: 0, y: 5)
    }
}
