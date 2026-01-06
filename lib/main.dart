import 'package:flutter/material.dart';
import 'dart:convert'; // Libreria per convertire JSON in oggetti Dart
import 'package:http/http.dart' as http; // Libreria per effettuare chiamate HTTP
import 'dart:html' as html;

// PUNTO DI INGRESSO DELL'APPLICAZIONE
// La funzione main() è il primo metodo eseguito quando l'app parte
void main() {
  runApp(const QuizApp()); // Avvia l'applicazione Flutter
}

// WIDGET PRINCIPALE DELL'APPLICAZIONE
// StatelessWidget = widget immutabile, il suo stato non cambia nel tempo
class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp: widget root che fornisce funzionalità Material Design
    return MaterialApp(
      title: 'Quiz Game',
      // Theme: definisce lo stile visivo dell'intera applicazione
      theme: ThemeData(
        primarySwatch: Colors.blue, // Colore principale dell'app
        useMaterial3: true, // Usa le linee guida Material Design 3
      ),
      home: const HomeScreen(), // Schermata iniziale dell'app
    );
  }
}

// MODELLO DATI PER LE DOMANDE DEL QUIZ
// Questa classe rappresenta una singola domanda con tutte le sue proprietà
class QuizQuestion {
  // Proprietà finali (immutabili dopo la creazione)
  final String question; // Testo della domanda
  final String correctAnswer; // Risposta corretta
  final List<String> allAnswers; // Lista di tutte le risposte (mescolate)
  final String difficulty; // Livello di difficoltà
  final String category; // Categoria della domanda

  // COSTRUTTORE: metodo chiamato quando creiamo un nuovo oggetto QuizQuestion
  QuizQuestion({
    required this.question,
    required this.correctAnswer,
    required this.allAnswers,
    required this.difficulty,
    required this.category,
  });

  // FACTORY CONSTRUCTOR: crea un oggetto QuizQuestion da JSON
  // Questo metodo è chiamato per convertire i dati JSON dell'API in oggetti Dart
  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    // Crea lista delle risposte combinando risposte sbagliate e corretta
    List<String> answers = List<String>.from(json['incorrect_answers']);
    answers.add(json['correct_answer']);
    answers.shuffle(); // Mescola le risposte in ordine casuale

    // Ritorna una nuova istanza di QuizQuestion
    return QuizQuestion(
      question: _decodeHtml(json['question']),
      correctAnswer: _decodeHtml(json['correct_answer']),
      allAnswers: answers.map((a) => _decodeHtml(a)).toList(),
      difficulty: json['difficulty'],
      category: _decodeHtml(json['category']),
    );
  }

  // METODO STATICO: decodifica entità HTML (es: &quot; diventa ")
  // Necessario perché l'API ritorna caratteri speciali codificati in HTML
  static String _decodeHtml(String text) {
    return text
        .replaceAll('&quot;', '"')
        .replaceAll('&#039;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"');
  }
}

// SCHERMATA INIZIALE (HOME SCREEN)
// StatelessWidget perché non ha stato che cambia
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold: fornisce la struttura base di una schermata Material Design
    return Scaffold(
      // AppBar: barra superiore dell'applicazione
      appBar: AppBar(
        title: const Text('Quiz Game'),
        centerTitle: true, // Centra il titolo
      ),
      // Body: contenuto principale della schermata
      body: Container(
        // Gradient: sfondo con gradiente di colori
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade300, Colors.blue.shade700],
          ),
        ),
        // Center: centra il contenuto figlio
        child: Center(
          // Column: dispone i widget figli in verticale
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, // Centra verticalmente
            children: [
              // Icona del quiz
              const Icon(
                Icons.quiz,
                size: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 30), // Spazio verticale
              // Titolo principale
              const Text(
                'Quiz Game',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              // Sottotitolo
              const Text(
                'Metti alla prova le tue conoscenze!',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 50),
              // PULSANTE PER INIZIARE IL QUIZ
              ElevatedButton(
                // onPressed: funzione chiamata quando il pulsante viene premuto
                onPressed: () {
                  // NAVIGAZIONE: passa alla schermata di selezione categoria
                  // Navigator.push aggiunge una nuova schermata allo stack
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CategoryScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 20,
                  ),
                  textStyle: const TextStyle(fontSize: 20),
                ),
                child: const Text('Inizia Quiz'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SCHERMATA DI SELEZIONE CATEGORIA E DIFFICOLTÀ
// StatefulWidget perché il suo stato cambia (selezione utente)
class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  // createState: crea l'oggetto State associato a questo widget
  State<CategoryScreen> createState() => _CategoryScreenState();
}

// STATE CLASS: contiene lo stato mutabile del widget
// Lo stato cambia quando l'utente seleziona difficoltà o numero domande
class _CategoryScreenState extends State<CategoryScreen> {
  // VARIABILI DI STATO
  String selectedDifficulty = 'medium'; // Difficoltà selezionata (default: medio)
  int numberOfQuestions = 10; // Numero di domande (default: 10)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impostazioni Quiz'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        // Column: layout verticale
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // Estende i widget orizzontalmente
          children: [
            const Text(
              'Seleziona la difficoltà:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Pulsanti per le difficoltà
            _buildDifficultyButton('Facile', 'easy'),
            _buildDifficultyButton('Medio', 'medium'),
            _buildDifficultyButton('Difficile', 'hard'),
            const SizedBox(height: 30),
            const Text(
              'Numero di domande:',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            // SLIDER: widget per selezionare un valore da un range
            Slider(
              value: numberOfQuestions.toDouble(), // Valore corrente
              min: 5, // Valore minimo
              max: 20, // Valore massimo
              divisions: 15, // Numero di intervalli discreti
              label: numberOfQuestions.toString(), // Etichetta visualizzata
              // onChanged: chiamato quando l'utente sposta lo slider
              onChanged: (value) {
                // setState: notifica a Flutter che lo stato è cambiato
                // Flutter ricostruisce il widget con il nuovo stato
                setState(() {
                  numberOfQuestions = value.toInt();
                });
              },
            ),
            Text(
              '$numberOfQuestions domande',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const Spacer(), // Spazio flessibile che spinge il pulsante in basso
            // PULSANTE AVVIA QUIZ
            ElevatedButton(
              onPressed: () {
                // NAVIGAZIONE CON PARAMETRI: passa dati alla schermata successiva
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => QuizScreen(
                      difficulty: selectedDifficulty, // Passa la difficoltà
                      numberOfQuestions: numberOfQuestions, // Passa il numero
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: const Text('Avvia Quiz'),
            ),
          ],
        ),
      ),
    );
  }

  // METODO PRIVATO: costruisce un pulsante per la selezione difficoltà
  Widget _buildDifficultyButton(String label, String value) {
    final isSelected = selectedDifficulty == value; // Verifica se è selezionato
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: () {
          // setState: aggiorna lo stato quando l'utente seleziona una difficoltà
          setState(() {
            selectedDifficulty = value;
          });
        },
        // Stile dinamico basato sulla selezione
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          backgroundColor: isSelected ? Colors.blue : Colors.transparent,
          foregroundColor: isSelected ? Colors.white : Colors.blue,
          side: BorderSide(color: Colors.blue, width: 2),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

// SCHERMATA DEL QUIZ PRINCIPALE
// StatefulWidget perché lo stato cambia (domanda corrente, punteggio, etc.)
class QuizScreen extends StatefulWidget {
  // PARAMETRI RICEVUTI dalla schermata precedente
  final String difficulty;
  final int numberOfQuestions;

  const QuizScreen({
    super.key,
    required this.difficulty,
    required this.numberOfQuestions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  // VARIABILI DI STATO DEL QUIZ
  List<QuizQuestion> questions = []; // Lista delle domande caricate dall'API
  int currentQuestionIndex = 0; // Indice della domanda corrente (parte da 0)
  int score = 0; // Punteggio dell'utente
  bool isLoading = true; // Indica se stiamo caricando le domande
  String? selectedAnswer; // Risposta selezionata dall'utente (nullable)
  bool hasAnswered = false; // Indica se l'utente ha già risposto

  @override
  // initState: chiamato UNA SOLA VOLTA quando lo stato viene creato
  // Perfetto per inizializzazioni e chiamate API
  void initState() {
    super.initState();
    fetchQuestions(); // Carica le domande all'avvio
  }

  // METODO ASINCRONO: carica domande dall'API OpenTriviaDB
  // Future<void>: indica che il metodo è asincrono e non ritorna nulla
  // async/await: gestisce operazioni asincrone in modo sincrono
  Future<void> fetchQuestions() async {
    try {
      // Costruisce l'URL dell'API con i parametri
      final url = 'https://opentdb.com/api.php?amount=${widget.numberOfQuestions}&difficulty=${widget.difficulty}&type=multiple';
      
      // HTTP GET: invia una richiesta GET all'API
      // await: aspetta che la richiesta sia completata prima di continuare
      final response = await http.get(Uri.parse(url));

      // Verifica il codice di stato HTTP (200 = successo)
      if (response.statusCode == 200) {
        // PARSING JSON: converte la stringa JSON in oggetti Dart
        final data = json.decode(response.body);
        final results = data['results'] as List;
        
        // setState: aggiorna lo stato con le domande caricate
        setState(() {
          // map: trasforma ogni elemento JSON in oggetto QuizQuestion
          questions = results.map((q) => QuizQuestion.fromJson(q)).toList();
          isLoading = false; // Caricamento completato
        });
      } else {
        throw Exception('Errore nel caricamento delle domande');
      }
    } catch (e) {
      // GESTIONE ERRORI: cattura qualsiasi errore durante il caricamento
      setState(() {
        isLoading = false;
      });
      // Mostra un messaggio di errore all'utente
      if (mounted) { // Verifica che il widget sia ancora montato
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Errore: $e')),
        );
      }
    }
  }

  // LOGICA DI VERIFICA RISPOSTA
  void checkAnswer(String answer) {
    if (hasAnswered) return; // Previene risposte multiple

    setState(() {
      selectedAnswer = answer; // Salva la risposta selezionata
      hasAnswered = true; // Marca che l'utente ha risposto
      
      // Verifica se la risposta è corretta
      if (answer == questions[currentQuestionIndex].correctAnswer) {
        score++; // Incrementa il punteggio se corretto
      }
    });

    // DELAYED: aspetta 2 secondi prima di passare alla prossima domanda
    // Dà tempo all'utente di vedere se ha risposto correttamente
    Future.delayed(const Duration(seconds: 2), () {
      // Verifica se ci sono altre domande
      if (currentQuestionIndex < questions.length - 1) {
        setState(() {
          currentQuestionIndex++; // Passa alla prossima domanda
          selectedAnswer = null; // Reset risposta selezionata
          hasAnswered = false; // Reset flag risposta
        });
      } else {
        // FINE QUIZ: naviga alla schermata risultati
        // pushReplacement: sostituisce la schermata corrente (non può tornare indietro)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              score: score, // Passa il punteggio finale
              totalQuestions: questions.length, // Passa il totale domande
            ),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // SCHERMATA DI CARICAMENTO
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Caricamento...')),
        body: const Center(child: CircularProgressIndicator()), // Spinner di caricamento
      );
    }

    // SCHERMATA DI ERRORE (se non ci sono domande)
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Errore')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Impossibile caricare le domande'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context), // Torna indietro
                child: const Text('Torna indietro'),
              ),
            ],
          ),
        ),
      );
    }

    // Ottiene la domanda corrente dalla lista
    final question = questions[currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        // Mostra progresso (es: "Domanda 1/10")
        title: Text('Domanda ${currentQuestionIndex + 1}/${questions.length}'),
        actions: [
          // Mostra il punteggio corrente nell'AppBar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                'Punteggio: $score',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // CARD CON LA DOMANDA
            Card(
              elevation: 4, // Ombreggiatura
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Mostra la categoria
                    Text(
                      question.category,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Mostra il testo della domanda
                    Text(
                      question.question,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            // PULSANTI DELLE RISPOSTE
            // map: crea un pulsante per ogni risposta possibile
            ...question.allAnswers.map((answer) {
              // LOGICA COLORE PULSANTE
              Color? buttonColor;
              if (hasAnswered) { // Se l'utente ha già risposto
                if (answer == question.correctAnswer) {
                  buttonColor = Colors.green; // Verde per risposta corretta
                } else if (answer == selectedAnswer) {
                  buttonColor = Colors.red; // Rosso per risposta sbagliata selezionata
                }
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: ElevatedButton(
                  // Disabilita pulsante se già risposto (onPressed: null)
                  onPressed: hasAnswered ? null : () => checkAnswer(answer),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(20),
                    backgroundColor: buttonColor, // Colore dinamico
                    foregroundColor: buttonColor != null ? Colors.white : null,
                  ),
                  child: Text(
                    answer,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }).toList(),
            const Spacer(), // Spinge la barra di progresso in basso
            // BARRA DI PROGRESSO
            // Mostra visivamente a che punto del quiz siamo
            LinearProgressIndicator(
              value: (currentQuestionIndex + 1) / questions.length, // Percentuale completamento
              minHeight: 8,
            ),
          ],
        ),
      ),
    );
  }
}

// SCHERMATA DEI RISULTATI FINALI
// StatelessWidget perché i risultati sono fissi
class ResultScreen extends StatelessWidget {
  // PARAMETRI ricevuti dalla schermata quiz
  final int score; // Numero risposte corrette
  final int totalQuestions; // Numero totale domande

  const ResultScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    // CALCOLO PERCENTUALE
    final percentage = (score / totalQuestions * 100).round();
    
    // LOGICA MESSAGGIO E ICONA basata sulla performance
    String message;
    IconData icon;
    Color color;

    if (percentage >= 80) {
      message = 'Eccellente!';
      icon = Icons.emoji_events; // Trofeo
      color = Colors.amber;
    } else if (percentage >= 60) {
      message = 'Buon lavoro!';
      icon = Icons.thumb_up; // Pollice su
      color = Colors.green;
    } else if (percentage >= 40) {
      message = 'Puoi fare di meglio!';
      icon = Icons.sentiment_neutral; // Faccina neutra
      color = Colors.orange;
    } else {
      message = 'Continua a studiare!';
      icon = Icons.sentiment_dissatisfied; // Faccina triste
      color = Colors.red;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Risultati'),
        automaticallyImplyLeading: false, // Rimuove pulsante "indietro"
      ),
      body: Container(
        // Sfondo con gradiente basato sulla performance
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withOpacity(0.3), color.withOpacity(0.7)],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icona grande basata sulla performance
                Icon(icon, size: 100, color: Colors.white),
                const SizedBox(height: 30),
                // Messaggio
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),
                // CARD CON PUNTEGGIO
                Card(
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(30.0),
                    child: Column(
                      children: [
                        const Text(
                          'Punteggio Finale',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Mostra punteggio (es: "8 / 10")
                        Text(
                          '$score / $totalQuestions',
                          style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Mostra percentuale (es: "80% Corretto")
                        Text(
                          '$percentage% Corretto',
                          style: const TextStyle(
                            fontSize: 20,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                // PULSANTE GIOCA ANCORA
                ElevatedButton(
                  onPressed: () {
                    // pushAndRemoveUntil: rimuove tutte le schermate precedenti dallo stack
                    // e naviga alla home (previene accumulo di schermate)
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                      (route) => false, // Rimuove tutte le route precedenti
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  child: const Text('Gioca Ancora'),
                ),
                const SizedBox(height: 15),
                // PULSANTE CAMBIA IMPOSTAZIONI
                OutlinedButton(
                  onPressed: () {
                    // Torna alla schermata di selezione difficoltà
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CategoryScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                    side: const BorderSide(color: Colors.white, width: 2),
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Cambia Impostazioni'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}