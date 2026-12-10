// Vertalingen: nl, en, de, fr, es (in die volgorde per tekst).
// Invulwaarden staan tussen accolades, bijv. {n}.

import 'package:flutter/widgets.dart';

import 'state.dart';

class L {
  L(this.lang) : _i = _index(lang);

  final String lang;
  final int _i;

  static const languages = ['nl', 'en', 'de', 'fr', 'es'];
  static const names = {
    'nl': 'Nederlands',
    'en': 'English',
    'de': 'Deutsch',
    'fr': 'Français',
    'es': 'Español',
  };

  static int _index(String lang) {
    final i = languages.indexOf(lang);
    return i < 0 ? 1 : i;
  }

  static L of(BuildContext context) => L(AppScope.of(context).lang);
  static L read(BuildContext context) => L(AppScope.read(context).lang);

  /// Tekst met optionele invulwaarden, bijv. t('result.score', {'c': '8'}).
  String t(String key, [Map<String, String> args = const {}]) {
    var s = _strings[key]?[_i] ?? key;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  static Iterable<String> get debugKeys => _strings.keys;
  static List<String> debugValues(String key) => _strings[key]!;
}

const Map<String, List<String>> _strings = {
  'app.title': ['Tafelflitser', 'Times Table Flash', 'Einmaleins-Blitz', 'Tables Éclair', 'Tablas Rápidas'],
  'home.pick': [
    'Welke tafels wil je oefenen?',
    'Which tables do you want to practise?',
    'Welche Reihen möchtest du üben?',
    'Quelles tables veux-tu réviser ?',
    '¿Qué tablas quieres practicar?',
  ],
  'home.all': ['Alle tafels', 'All tables', 'Alle Reihen', 'Toutes les tables', 'Todas las tablas'],
  'home.how': [
    'Hoe wil je oefenen?',
    'How do you want to practise?',
    'Wie möchtest du üben?',
    'Comment veux-tu t’entraîner ?',
    '¿Cómo quieres practicar?',
  ],
  'mode.practice': ['Rustig oefenen', 'Practise', 'In Ruhe üben', 'S’entraîner', 'Practicar con calma'],
  'mode.practice.sub': [
    'Zonder tijd. Foute sommen komen terug.',
    'No timer. Mistakes come back.',
    'Ohne Zeit. Fehler kommen wieder.',
    'Sans chrono. Les erreurs reviennent.',
    'Sin tiempo. Los errores vuelven.',
  ],
  'mode.choice': ['Meerkeuze', 'Multiple choice', 'Auswahl', 'Choix multiple', 'Opción múltiple'],
  'mode.choice.sub': [
    'Kies het goede antwoord.',
    'Pick the right answer.',
    'Wähle die richtige Antwort.',
    'Choisis la bonne réponse.',
    'Elige la respuesta correcta.',
  ],
  'mode.flash': ['Flitsen', 'Flash', 'Blitz', 'Éclair', 'Relámpago'],
  'mode.flash.sub': [
    '{n} seconden per som.',
    '{n} seconds per question.',
    '{n} Sekunden pro Aufgabe.',
    '{n} secondes par calcul.',
    '{n} segundos por operación.',
  ],
  'mode.flash.subLook': [
    '{n} seconden kijken, hardop zeggen.',
    'Look for {n} seconds, say it out loud.',
    '{n} Sekunden schauen, laut sagen.',
    'Regarde {n} secondes, dis-le à voix haute.',
    'Mira {n} segundos y dilo en voz alta.',
  ],
  'home.unlock.title': [
    'Speel met alle tafels',
    'Play with all tables',
    'Spiele mit allen Reihen',
    'Joue avec toutes les tables',
    'Juega con todas las tablas',
  ],
  'home.unlock.sub': [
    'Tafels 3, 4, 6, 7, 8 en 9 erbij.',
    'Add tables 3, 4, 6, 7, 8 and 9.',
    'Dazu die Reihen 3, 4, 6, 7, 8 und 9.',
    'Ajoute les tables de 3, 4, 6, 7, 8 et 9.',
    'Añade las tablas del 3, 4, 6, 7, 8 y 9.',
  ],
  'table.label': ['Tafel van {n}', '{n} times table', '{n}er-Reihe', 'Table de {n}', 'Tabla del {n}'],
  'table.locked': ['op slot', 'locked', 'gesperrt', 'verrouillée', 'bloqueada'],
  'stars.label': ['{n} van 3 sterren', '{n} of 3 stars', '{n} von 3 Sternen', '{n} sur 3 étoiles', '{n} de 3 estrellas'],
  'times.word': ['keer', 'times', 'mal', 'fois', 'por'],
  'key.ok': ['OK', 'OK', 'OK', 'OK', 'OK'],
  'key.delete': ['Wissen', 'Delete', 'Löschen', 'Effacer', 'Borrar'],
  'game.good1': ['Goed zo!', 'Well done!', 'Super!', 'Bravo !', '¡Muy bien!'],
  'game.good2': ['Top!', 'Great!', 'Klasse!', 'Génial !', '¡Genial!'],
  'game.good3': ['Knap!', 'Brilliant!', 'Toll!', 'Excellent !', '¡Estupendo!'],
  'game.wrong': ['Bijna! {sum} = {ans}', 'Almost! {sum} = {ans}', 'Fast! {sum} = {ans}', 'Presque ! {sum} = {ans}', '¡Casi! {sum} = {ans}'],
  'game.wrongPlain': ['Helaas, niet goed.', 'Not quite.', 'Leider falsch.', 'Pas tout à fait.', 'No es correcto.'],
  'game.late': ['Tijd op! {sum} = {ans}', 'Time’s up! {sum} = {ans}', 'Zeit um! {sum} = {ans}', 'Temps écoulé ! {sum} = {ans}', '¡Se acabó el tiempo! {sum} = {ans}'],
  'game.latePlain': ['Tijd op!', 'Time’s up!', 'Zeit um!', 'Temps écoulé !', '¡Se acabó el tiempo!'],
  'game.next': ['Verder', 'Next', 'Weiter', 'Suivant', 'Siguiente'],
  'game.sayIt': [
    'Zeg het antwoord hardop',
    'Say the answer out loud',
    'Sag die Antwort laut',
    'Dis la réponse à voix haute',
    'Di la respuesta en voz alta',
  ],
  'game.progress': ['Som {i} van {n}', 'Question {i} of {n}', 'Aufgabe {i} von {n}', 'Calcul {i} sur {n}', 'Operación {i} de {n}'],
  'game.quit': ['Stoppen', 'Stop', 'Beenden', 'Arrêter', 'Salir'],
  'game.quit.title': ['Stoppen met deze ronde?', 'Stop this round?', 'Diese Runde beenden?', 'Arrêter cette partie ?', '¿Salir de esta ronda?'],
  'game.quit.no': ['Doorgaan', 'Keep going', 'Weitermachen', 'Continuer', 'Seguir'],
  'result.title': ['Klaar!', 'Done!', 'Geschafft!', 'Terminé !', '¡Hecho!'],
  'result.score': [
    '{c} van {n} in één keer goed',
    '{c} of {n} right first time',
    '{c} von {n} beim ersten Mal richtig',
    '{c} sur {n} justes du premier coup',
    '{c} de {n} correctas a la primera',
  ],
  'result.perfect': [
    'Alles in één keer goed. Knap gedaan!',
    'All right first time. Brilliant!',
    'Alles beim ersten Mal richtig. Toll!',
    'Tout juste du premier coup. Bravo !',
    'Todo bien a la primera. ¡Genial!',
  ],
  'result.mistakes': [
    'Deze nog even oefenen:',
    'Practise these again:',
    'Diese noch einmal üben:',
    'À revoir :',
    'Practica estas otra vez:',
  ],
  'result.looked': [
    'Je hebt {n} sommen geflitst. Goed bezig!',
    'You flashed through {n} questions. Keep it up!',
    'Du hast {n} Aufgaben geblitzt. Weiter so!',
    'Tu as fait {n} calculs éclair. Continue !',
    'Has hecho {n} operaciones relámpago. ¡Sigue así!',
  ],
  'result.again': ['Nog een ronde', 'Play again', 'Noch eine Runde', 'Rejouer', 'Otra ronda'],
  'result.home': ['Naar start', 'Back to start', 'Zum Start', 'Retour à l’accueil', 'Volver al inicio'],
  'settings.title': ['Instellingen', 'Settings', 'Einstellungen', 'Réglages', 'Ajustes'],
  'settings.language': ['Taal', 'Language', 'Sprache', 'Langue', 'Idioma'],
  'settings.round': ['Sommen per ronde', 'Questions per round', 'Aufgaben pro Runde', 'Calculs par partie', 'Operaciones por ronda'],
  'settings.flash': ['Flitsen', 'Flash', 'Blitz', 'Éclair', 'Relámpago'],
  'settings.flashTime': [
    'Tijd per som: {n} sec',
    'Time per question: {n} sec',
    'Zeit pro Aufgabe: {n} Sek.',
    'Temps par calcul : {n} s',
    'Tiempo por operación: {n} s',
  ],
  'settings.showAnswer': ['Antwoord laten zien', 'Show the answer', 'Antwort zeigen', 'Montrer la réponse', 'Mostrar la respuesta'],
  'settings.showAnswer.sub': [
    'Na de tijd of bij een fout verschijnt het goede antwoord.',
    'When time is up or after a mistake, the right answer appears.',
    'Nach Ablauf der Zeit oder bei einem Fehler erscheint die richtige Antwort.',
    'À la fin du temps ou après une erreur, la bonne réponse s’affiche.',
    'Al acabar el tiempo o tras un error aparece la respuesta correcta.',
  ],
  'settings.typing': ['Zelf intikken', 'Type the answer', 'Antwort eintippen', 'Taper la réponse', 'Escribir la respuesta'],
  'settings.typing.sub': [
    'Uit: kijken en hardop zeggen, de app gaat vanzelf verder.',
    'Off: look and say it out loud, the app moves on by itself.',
    'Aus: schauen und laut sagen, die App macht von selbst weiter.',
    'Désactivé : regarde et dis-le, l’appli continue toute seule.',
    'Desactivado: mira y dilo en voz alta, la app sigue sola.',
  ],
  'settings.full': ['Volledige versie', 'Full version', 'Vollversion', 'Version complète', 'Versión completa'],
  'settings.unlocked': [
    'Alle tafels zijn ontgrendeld. Bedankt!',
    'All tables are unlocked. Thank you!',
    'Alle Reihen sind freigeschaltet. Danke!',
    'Toutes les tables sont débloquées. Merci !',
    'Todas las tablas están desbloqueadas. ¡Gracias!',
  ],
  'settings.unlock': ['Alle tafels ontgrendelen', 'Unlock all tables', 'Alle Reihen freischalten', 'Débloquer toutes les tables', 'Desbloquear todas las tablas'],
  'settings.restore': ['Aankoop herstellen', 'Restore purchase', 'Kauf wiederherstellen', 'Restaurer l’achat', 'Restaurar compra'],
  'settings.reset': ['Sterren wissen', 'Clear stars', 'Sterne löschen', 'Effacer les étoiles', 'Borrar estrellas'],
  'settings.reset.body': [
    'Alle verdiende sterren worden gewist.',
    'All earned stars will be cleared.',
    'Alle gesammelten Sterne werden gelöscht.',
    'Toutes les étoiles gagnées seront effacées.',
    'Se borrarán todas las estrellas ganadas.',
  ],
  'settings.reset.yes': ['Wissen', 'Clear', 'Löschen', 'Effacer', 'Borrar'],
  'settings.privacy': [
    'Deze app verzamelt geen gegevens en toont geen reclame. Alles blijft op dit toestel.',
    'This app collects no data and shows no ads. Everything stays on this device.',
    'Diese App sammelt keine Daten und zeigt keine Werbung. Alles bleibt auf diesem Gerät.',
    'Cette appli ne collecte aucune donnée et n’affiche aucune publicité. Tout reste sur cet appareil.',
    'Esta app no recoge datos ni muestra anuncios. Todo se queda en este dispositivo.',
  ],
  'cancel': ['Annuleren', 'Cancel', 'Abbrechen', 'Annuler', 'Cancelar'],
  'gate.title': ['Vraag het aan een volwassene', 'Ask a grown-up', 'Frag einen Erwachsenen', 'Demande à un adulte', 'Pregunta a un adulto'],
  'gate.body': [
    'Typ dit getal in cijfers:',
    'Type this number in digits:',
    'Tippe diese Zahl in Ziffern:',
    'Tape ce nombre en chiffres :',
    'Escribe este número en cifras:',
  ],
  'gate.wrong': [
    'Dat klopt niet. Hier is een nieuw getal.',
    'That’s not right. Here’s a new number.',
    'Das stimmt nicht. Hier ist eine neue Zahl.',
    'Ce n’est pas ça. Voici un nouveau nombre.',
    'No es correcto. Aquí tienes otro número.',
  ],
  'unlock.title': ['Volledige versie', 'Full version', 'Vollversion', 'Version complète', 'Versión completa'],
  'unlock.body': [
    'Oefen alle tafels van 1 tot en met 10, ook door elkaar. Eenmalige aankoop: geen abonnement en geen reclame.',
    'Practise every table from 1 to 10, mixed too. One-time purchase: no subscription and no ads.',
    'Übe alle Reihen von 1 bis 10, auch gemischt. Einmaliger Kauf: kein Abo und keine Werbung.',
    'Révise toutes les tables de 1 à 10, même mélangées. Achat unique : sans abonnement ni publicité.',
    'Practica todas las tablas del 1 al 10, también mezcladas. Compra única: sin suscripción ni anuncios.',
  ],
  'unlock.buy': ['Kopen voor {price}', 'Buy for {price}', 'Kaufen für {price}', 'Acheter pour {price}', 'Comprar por {price}'],
  'unlock.done': [
    'Gelukt! Alle tafels staan open.',
    'Done! All tables are unlocked.',
    'Geschafft! Alle Reihen sind frei.',
    'C’est fait ! Toutes les tables sont débloquées.',
    '¡Listo! Todas las tablas están desbloqueadas.',
  ],
  'buy.error': [
    'De aankoop is niet gelukt. Probeer het later opnieuw.',
    'The purchase didn’t go through. Please try again later.',
    'Der Kauf hat nicht geklappt. Bitte versuche es später noch einmal.',
    'L’achat n’a pas abouti. Réessaie plus tard.',
    'La compra no se ha completado. Inténtalo más tarde.',
  ],
  'buy.unavailable': [
    'De winkel is nu niet bereikbaar.',
    'The store can’t be reached right now.',
    'Der Store ist gerade nicht erreichbar.',
    'La boutique n’est pas joignable pour le moment.',
    'La tienda no está disponible ahora.',
  ],
  'buy.restoreDone': [
    'Klaar. Was er al een aankoop, dan staan alle tafels nu open.',
    'Done. If you bought it before, all tables are now unlocked.',
    'Fertig. Falls schon gekauft, sind jetzt alle Reihen frei.',
    'C’est fait. Si l’achat existait déjà, toutes les tables sont débloquées.',
    'Listo. Si ya lo compraste, todas las tablas están desbloqueadas.',
  ],
};
