\version "2.26.0"

  #(set-global-staff-size 20) % Taille globale de la partition, defaut : 20

\header {
    
  % Au centre : petit titre en haut, gros titre juste en dessous
  dedication = \markup \column {
    \fontsize #-0.4 "From COCO"
    \vspace #0.5 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  }
  title = \markup \column {
    \fontsize #2.5 "REMEMBER ME"
    \vspace #0.5
  }

   subtitle = "(Ernesto de la CRUZ)"

  % À gauche
 % poet = \markup \fontsize #-0.5 \override #'(baseline-skip . 2) \left-column {
    %\bold "PART 5"
    poet = \markup \fontsize #-0.5 \bold { "Tuba Si" \flat }
 % }


  % À droite sur 3 lignes (uniquement via composer)
  composer = \markup \fontsize #0 \override #'(baseline-skip . 2.2) \right-column {
    \bold "Words and Music by"
    \bold "KRISTEN ANDERSON-LOPEZ and ROBERT LOPEZ"
    \italic"Arranged by JOHNNIE VINSON"
  }
}


\paper {
  system-system-spacing = % Gérer espace entre les portées.
    #'((basic-distance . 6)
       (minimum-distance . 5)
       (padding . 1)
       (stretchability . 50))
  ragged-bottom = ##f       % Étire toutes les pages complètes (déjà actif par défaut)
  ragged-last-bottom = ##f  % Étire aussi la dernière page jusqu'en bas

  %markup-system-spacing.basic-distance = #2 % <= ajuster cette valeur pour espace entre titre et portée.
  % Optionnel : garantit un écart minimal même si la page est très chargée
  %markup-system-spacing.padding = #2
}

% 1. Déclaration de la variable contenant les 3 réglages
gros_marcato_style = {
  \once \override Script.outside-staff-priority = #450
  \once \override Script.staff-padding = #1.5
  \once \override Script.font-size = #3
}

% 2. Définition de la commande \carre qui prend un texte en paramètre
carre = #(define-music-function (texte) (markup?)
  #{
    \once \override Score.RehearsalMark.padding = #1.5
    \once \override Score.RehearsalMark.self-alignment-X = #CENTER
    
    % 1. Priorité à la barre de mesure (simple ou double) si elle est visible, sinon l'armure (début de ligne)
    \once \override Score.RehearsalMark.break-align-symbols = #'(staff-bar key-signature)
    
    % 2. Force le centrage exact sur le milieu des doubles barres (niveau Staff)
    \once \override Staff.BarLine.break-align-anchor-alignment = #CENTER
    
    % 3. Force le centrage exact sur l'armure en début de ligne (niveau Staff)
    \once \override Staff.KeySignature.break-align-anchor-alignment = #CENTER
    
    \mark \markup
      \override #'(thickness . 0.6)
      \override #'(box-padding . 0.5)
      \box \fontsize #-2 #texte
  #})

  "id: software" = copisteria

\layout {
  \context {
    \Staff
    printKeyCancellation = ##f
    
     %\Score % ou \Staff pour une seule portée
    % Éloigne les nuances de la portée (défaut : 1.2)
    \override DynamicLineSpanner.staff-padding = #1.2
    % Éloigne les nuances des notes graves/liaisons (défaut : 0.6)
    \override DynamicLineSpanner.padding = #0.6
  }
  \context {
    \Score
    autoBeaming = ##f
  }
}
Tuba = \relative c, { %\transpose c c {
  \clef bass
  \key es \major
  \numericTimeSignature % Remplace le "C" par "4/4"
  \time 4/4
  \override Score.MetronomeMark.padding = #2
  \tempo \markup \fontsize #-0.5 \left-column {
    \line { \smaller \general-align #Y #DOWN \note {4} #UP "= 80" }
    \italic "Moderately Slow"
  }
  \compressEmptyMeasures % Regroupe les mesures vides consécutives
  \autoBeamOn

  \override DynamicLineSpanner.staff-padding = #5 % Ecart note - nuance
  \override Script.padding = #0.6 % Ecarte les points des staccati.

  aes'1\f | % 01
  g4\> b! c2 | % 02
  bes!4\mf bes2 bes4 | % 03
  bes,1\>_\markup { \italic "rit." } | % 04
  \carre "5"
  \once \override MultiMeasureRestText.parent-alignment-X = #LEFT
  \once \override MultiMeasureRestText.self-alignment-X = #LEFT
  \once \override MultiMeasureRestText.padding = #2
  R1*7\!_\markup { \italic "a tempo" } | % 7 mesures vides (R1 pour une mesure à 4/4, multiplié par 7) %05
  r2 \once \override TextScript.staff-padding = #5
  bes'_\markup { \bold "mp" \italic "rit." } | % 12
  \carre "13"
  \once \override TextScript.staff-padding = #5
  es,2._\markup { \italic "   a tempo" }
  es4 | \break % 13

  \barNumberCheck #14
  ces'2. aes4 | % 14
  es2. es4 | % 15
  bes'2\< es,4 es | % 16
  aes1\mf | % 17
  g4\> b c c | % 18
  ces1 \p | % 19
  r1_\markup { \italic "rit." } \bar "||" \break % 20

  \barNumberCheck #21
  \carre "21"
  \tempo \markup \fontsize #-0.5 \left-column {
    \line { \smaller \general-align #Y #DOWN \note {4} #UP "= 112" }
    \italic "Suddenly Fast"
  }
  es,4-.\mf bes-. es-. bes'-. | % 21
  aes-. es-. bes'-. bes-. | % 22
  es,4-. bes-. es-. es-. | % 23
  <<                   % 2. Début du passage simultané (en même temps)
    { bes1 }           %    -> Couche A : la ronde tenue
    { s2.\> s4\mp }    %    -> Couche B : les silences invisibles qui portent la nuance
  >> |                 % 3. Fin du passage simultané
  \carre "25"
  es4-.\mf bes'-.^\markup { \musicglyph "scripts.segno" } es,-. bes'-. | % 25
  ces-. ces-. aes-. ces-. | \break % 26

  \barNumberCheck #27
  es,-. bes'-. es,-. bes-. | % 27
  des-. des-. g-. g-. | % 28
  c,-. g'-. c,-. c-. | % 29
  des-. aes'-. es-. es-. | % 30
  aes-. es-. aes-. aes-. | % 31
  \gros_marcato_style
  b^\marcato r r8 bes,!-.\mf c-. d-. | \break % 32

  \barNumberCheck #33
  es4-. bes'-. es,-. bes'-. | % 33
  b-. f-. b-. f-. | % 34
  es-. bes'!-. es, bes' | % 35
  bes bes es, es | % 36
  <<
    {aes es aes es} % 37
    { s2... s16^\markup { \right-align \concat { \bold "To Coda " \musicglyph "scripts.coda" } } }
  >> | \break

  \barNumberCheck #38
  g4-. b-. c-. ges-. | % 38
  f4. f8 f4. f8 | % 39
  \gros_marcato_style
  bes4^\marcato r bes,8-. bes-. c-. d-. |  % 40
  es4-. bes2.-> | % 41
  \carre "42"
  es4.\f g8( g4) bes | % 42
  aes4. bes8( bes4) bes | \break % 43

  \barNumberCheck #44
  es,4. g8( g4) bes | % 44
   <<
    {bes,1\>} % 37
    { s2... s16\!^\markup { \right-align \concat { \bold "D.S. al Coda" } }}
  >> |\bar "||"

  % 1. Arrêt propre de la portée
  \stopStaff
  \cadenzaOn
  %\omit Staff.BarLine % Empêche toute barre de mesure fantôme

  % 2. Espace blanc pur (ajuste le #12 selon la largeur voulue)
  \once \override TextScript.X-extent = #'(0 . 12)
  s4-\markup { "" }

  % 3. Reprise de la portée
  \undo \omit Staff.BarLine
  \cadenzaOff
  \startStaff
  \set Staff.forceClef = ##t % Force l'affichage de la clé
  \key es \major             % Réaffiche l'armure (mets la tonalité de ton morceau)

  g'4-- b!-- c--  b! -- | % 46
%{
  \carre "9"
  \barNumberCheck #09
  \repeat unfold 2 {c-. r g'-. r |} % 09 et 10
  bes,-. r bes-. r | % 11
  es-. r bes'-. r | % 12
  aes-. r aes-. r | % 13
  es-. r c-. r | % 14
  f-. r bes,-. r | % 15
  es-. d-. c-. bes-. | \break% 16

  \carre "17"
  \barNumberCheck #17
  c4-.\mf r g'-. r | % 17
  \repeat unfold 2 {c,-. r g'-. r |} % 18 et 19
  c,-. r fis-. g-. | % 20
  \repeat unfold 3 {c,-. r g'-. r |} % 21 à 23
  des r bes bes | \break % 24

  \carre "25"
  \barNumberCheck #25
  \repeat unfold 4 {c-. r g'-. r |} % 25 à 28
  \once \override TextScript.padding = #1.5
  aes-._\markup \italic "cresc." r a-. r | % 29
  bes-. r8 c8( c4) c-. | % 30
  f,-. r bes4. es,8_>\f | % 31
  r4 d4-. c-. bes-. | \break  % 32

  \barNumberCheck #33
  \carre "33"
  \once \override TextScript.padding = #1
  c-.\mf^\markup \fontsize #-1.5 \italic "stagger breathing as needeed" bes'-. aes-. g-. | % 33
  f-. es-. d-.c-. | % 34
  c'-. bes-. aes-. g-. | % 35
  f-. es-. d-. c-. | % 36
  c'-. bes-. aes-. g-. | % 37
  f-. es-. d-. aes'-. | % 38
  c,-. r4 r2 | % 39
  r2 r4 
    \once \override DynamicLineSpanner.staff-padding = #3.5 % Remonte uniquement ce \f
      g'-.\f | \break% 40

  \carre "41"
  \barNumberCheck #41
  \repeat unfold 3 { % 41 à 46
    c-. bes-. aes-. g-. |
    f-. es-. d-. c-. |
  }
   c' aes g g | % 47
   c, r4 r2 \bar ":|." \break % 48

  \carre "49"
  \barNumberCheck #49
  bes4-.\mp r f'-. r | % 49
  bes-. r8 aes8( aes4) f-. | % 50
  es-. r bes-. r | % 51
  es-. es-. d-. c-. | % 52
  bes4-. r f'-. r | % 53
  bes-. r8 aes8( aes4) f-. | % 54
  es-. r bes-. r | \break % 55

  \barNumberCheck #56
  c-. r8 e8( e4) g-. | % 56
  \carre "57"
  \once \override TextScript.padding = #1.5
  aes-._\markup \italic "cresc." r aes-. r | % 57
  a-. r a-. r | % 58
  bes-. r g-. r | % 59
  c-. bes-. aes?-. g-. | %60
  \once \override DynamicLineSpanner.staff-padding = #1.5 % Remonte uniquement ce \f
  f-.\f r f-. r | % 61
  bes,-. r bes-. r | \break % 62

  \barNumberCheck #63
  es-. r b-. r | % 63
  es-. es-. d-. des-. | % 64
  \carre "65"
  \repeat unfold 2 {c-. r g'-. r |} % 65 et 66
  c,-. r bes-. r | % 67
  es-. r bes'-. r | % 68
  \repeat unfold 2 {c,-. r  fis-. g-. |} \break % 69 et 70

  \barNumberCheck #71
  f!-. r f-. r | % 71
  bes,-. c-. cis-. d-. | % 72
  \carre "73"
  c!-. r g'-. r | % 73
  c,-. r g'-. r| % 74
  bes,-. r bes-. r | % 75
  es-. r bes'-. r | % 76
  aes-. r a-. r | % 77
  bes-. r es,-. r | \break % 78

  \barNumberCheck #79
  \carre "79"
  \once \override TextScript.padding = #1.5
  ges-._\markup \italic "cresc." r des-. r | % 79
  ges-. f-. es-. des-. | % 80
  f-. r f-. r | % 81
  bes,-. bes-. c-. d-. | % 82
  es-.\ff d-. c-. bes-. | % 83
  aes'-. g-. f-. es-. | % 84
  r1 | % 85
  r2 \gros_marcato_style es4^\marcato r4 \bar "|." % 86 
  
%}
  
}

% The score definition
\score {
    \new Staff = "P1"
      
           \transpose c c {\Tuba}
        }
      

  \layout { % etendre les barres de répétitons de mesures groupées
    \override MultiMeasureRest.expand-limit = #1
    \override MultiMeasureRest.springs-and-rods = #ly:spanner::set-spacing-rods
    \override MultiMeasureRest.minimum-length = #10
    
   % Aplatit réellement la courbe (défaut : 1.0 -> passez à 0.4 ou 0.5)
    \override Tie.details.height-limit = #0.4
    % Rapproche les pointes de la liaison des têtes de notes
    \override Tie.details.note-head-gap = #2.1
    % Réduit l'écartement vertical par rapport à l'axe de la note
    \override Tie.details.outer-tie-vertical-distance-symmetry-penalty-factor = #-3

    \context {
    \Score
    \override NonMusicalPaperColumn.line-break-permission = ##f
  }
  }
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 100 }






