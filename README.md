# Quiz Game  
**Autore:** Jacopo Rigo

## Descrizione del progetto
**Quiz Game** è un’applicazione sviluppata in **Flutter** che consente all’utente di svolgere un quiz a scelta multipla.  
Le domande vengono recuperate dinamicamente tramite una **API REST** (Open Trivia Database), permettendo di personalizzare l’esperienza di gioco in base a difficoltà e numero di domande.

L’app è strutturata su più schermate e utilizza la navigazione Flutter per gestire il flusso del quiz.

---

## Funzionalità principali
- Schermata iniziale con avvio del quiz
- Selezione della difficoltà:
  - Facile
  - Media
  - Difficile
- Selezione del numero di domande (da 5 a 20)
- Domande a scelta multipla con risposte casuali
- Feedback visivo immediato (risposta corretta/errata)
- Punteggio aggiornato in tempo reale
- Barra di avanzamento del quiz
- Schermata finale con valutazione del risultato

---

## Flusso dell’app
1. **HomeScreen** → avvio del quiz
2. **CategoryScreen** → scelta impostazioni
3. **QuizScreen** → svolgimento del quiz
4. **ResultScreen** → visualizzazione del punteggio finale

---

## Scelte di sviluppo

### Recupero delle domande tramite API
Le domande vengono caricate tramite una richiesta HTTP all’endpoint di **Open Trivia Database**.  
Questo approccio permette di:
- avere domande sempre diverse
- evitare dati statici nel codice
- rendere l’app facilmente estendibile

La richiesta include parametri dinamici come difficoltà e numero di domande.

---

### Modellazione dei dati
È stata creata la classe `QuizQuestion` per rappresentare una domanda del quiz.  
La classe:
- incapsula domanda, risposte, categoria e difficoltà
- utilizza un factory constructor `fromJson()` per convertire i dati JSON
- include una funzione di **decodifica HTML** per correggere caratteri speciali restituiti dall’API

---

### Gestione dello stato
La schermata del quiz utilizza un `StatefulWidget` per gestire:
- indice della domanda corrente
- punteggio
- stato di caricamento
- risposta selezionata
- blocco delle risposte dopo la selezione

Questo garantisce coerenza dell’interfaccia e impedisce risposte multiple alla stessa domanda.

---

### Navigazione tra schermate
La navigazione avviene tramite `Navigator.push`, `pushReplacement` e `pushAndRemoveUntil`, permettendo:
- avanzamento corretto tra le schermate
- reset completo del quiz al termine
- ritorno rapido alla home o alle impostazioni

---

## Gestione errori
- Se il caricamento delle domande fallisce, l’app mostra un messaggio di errore
- Viene mantenuta la stabilità dell’app senza crash
- È possibile tornare alla schermata precedente

---

## Note tecniche

### Mescolamento delle risposte
Le risposte vengono mischiate tramite `shuffle()` per evitare che la risposta corretta sia sempre nella stessa posizione.

### Compatibilità Web
Il progetto utilizza `dart:html`, risultando compatibile con **Flutter Web** oltre che con mobile.