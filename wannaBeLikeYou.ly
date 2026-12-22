\version "2.26.0"


  #(set-global-staff-size 20) % Taille globale de la partition, defaut : 20


\header {
   
  % Au centre : petit titre en haut, gros titre juste en dessous
  dedication = \markup \column {
    \fontsize #-0.8 "From Walt Disney's THE JUNGLE BOOK"
    \vspace #0.2 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  }
  title = \markup \column {
    \fontsize #2.5 "I WAN'NA BE LIKE YOU"
    \vspace #00.5
  }

  subtitle = \markup \column {
    "(The Monkey Song)"
    \vspace #0.8
  }

  % À gauche
 % poet = \markup \fontsize #-0.5 \override #'(baseline-skip . 2) \left-column {
    %\bold "PART 5"
    poet = \markup \fontsize #-0.5 \bold { "Tuba Si" \flat }
 % }

  % À droite sur 3 lignes (uniquement via composer)
  composer = \markup \fontsize #0 \override #'(baseline-skip . 2.2) \right-column {
    \bold "Words and Music by RICHARD M. SHERMAN"
    \vspace #0.1
    \bold "and ROBERT B. SHERMAN"
    \vspace #0.2
  }

  arranger = \markup \italic "Arranged by JOHN BERRY" % S'affiche en haut à droite, sous le compositeur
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
  \override Script.direction = #UP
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
    autoBeaming = ##f     % Remplace le marcato par un grand chapeau à deux branches fines égales
    \override Script.stencil = #(lambda (grob)
      (if (equal? (ly:grob-property grob 'script-type) "marcato")
          (grob-interpret-markup grob
            (markup #:override '(thickness . 1.2)
                    #:combine (#:draw-line '(-0.5 . -1.6))
                              (#:draw-line '(0.5 . -1.6))))
          (ly:script-interface::print grob)))


      \override MultiMeasureRest.expand-limit = #1
    \override MultiMeasureRest.springs-and-rods = #ly:spanner::set-spacing-rods
    \override MultiMeasureRest.minimum-length = #10
   
    %\override NonMusicalPaperColumn.line-break-permission = ##f
    \override TextScript.padding = #2 % Espace entre la portée et le texte au dessus

    \override DynamicText.font-size = #-1.5 % Taille des nuances
  }

   \context {
    \Voice
    \override Script.before-line-breaking =
    #(lambda (grob)
       (let ((type (ly:event-property (event-cause grob) 'articulation-type)))
         (if (member type '(marcato "marcato"))
             (begin
               (ly:grob-set-property! grob 'direction UP)
               (ly:grob-set-property! grob 'outside-staff-priority 450)
               (ly:grob-set-property! grob 'staff-padding 1.5)
               (ly:grob-set-property! grob 'stencil
                 (make-path-stencil
                   '(moveto -0.52 0.0   ; Bas gauche extérieur (largeur totale)
                     lineto -0.05 1.5  ; Sommet gauche (pointe supérieure)
                     lineto  0.07 1.5  ; Sommet droit (épaisseur de la pointe)
                     lineto  0.52 0.0   ; Bas droite extérieur
                     lineto  0.26 0.0   ; Bas droite intérieur -> branche droite ÉPAISSE (0.25)
                     lineto  -0.07 1.15  ; Creux intérieur du V
                     lineto -0.44 0.0   ; Bas gauche intérieur -> branche gauche FINE (0.14)
                     closepath)
                   0.02  ; Léger lissage des angles (0 = angles ultra-piquants)
                   1 1 #t)))))) % #t = remplit la forme en noir
  }

}

sauts = {
  s4
  s1*4 \break
  \repeat unfold 9 { s1*5 \break }
  s1*10 \break
  s1*13 \break
  s1*12 \break
  s1*4 \break
  s1*4 \break
  s1*5 \break
}

Tuba = \relative c, {
  \override Staff.Clef.full-size-change = ##t
  \clef bass
  \key bes \major
  \numericTimeSignature % Remplace le "C" par "4/4"
  \time 4/4
  \override Score.MetronomeMark.padding = #2
  \tempo \markup \fontsize #-0.5 \left-column {
    \line { \smaller \general-align #Y #DOWN \note {2} #UP "= 80" }
    \italic "Moderate Latin"
  }
  \compressEmptyMeasures % Regroupe les mesures vides consécutives
  \autoBeamOn


  \override DynamicLineSpanner.staff-padding = #3.5 % Ecart note - nuance
  \override Script.padding = #0.6 % Ecarte les points des staccati.

  \partial 4
  f4_.\mf | % 00
  bes_. r f2_> | % 01
  bes4_.  bes_. f2_> |% 02
  bes4_. r f2_> | % 03
  bes4_. r8 f8_>~ f4 f_.\f | % 04
  
  bes_. r f2_> | % 05
  bes4_.  bes_. f2_> |% 06
  bes4_. r f2_> | % 07
  bes4_. r8 d8->~d2 | % 08
  g,4^^ r d2_> | % 09

  g4_. g_. d2_> | % 10
  g4_._\markup { \fontsize #-1.5 \bold "Dim. Poco a Poco" } r d2_> | % 11
  g4_. r8 d8_>~ d4 d_. | % 12
  \carre "13"
  g4.\mf^\markup { \hspace #2.4 \musicglyph "scripts.segno" } d8~ d2 | % 13
  g4. d8_>~ d2 | % 14

  g4. d8_>~ d2 | % 15
  \repeat unfold 3 { d4. a'8~ a2 | } % 16 à 18
  d,4. d8~ d2 | % 19

  g4. d8~ d4 d_. | % 20
  \carre "21"
  \repeat unfold 3 { g4. d8~ d2 | } % 21 à 23
  \repeat unfold 3 { d4. a'8~ a2 | } % 24 à 26

  d,4. d8~ d2 | % 27
  g4_. g_. f2\f | % 28
  \carre "29"
  bes4_.  bes_. f2 |% 29

  bes4_. r bes2 | % 30
  g4_. g_. d'2 | % 31
  g,4_. r g2 | % 32
  c4_. c_. g2 | % 33
  c4_. r f,4. r8 | % 34

  bes4 bes_. f4. r8 | % 35
  r1 | % 36
  \carre "37"
  bes4^^  bes_. f2 |% 37
  bes4_. r bes2 | % 38
  g4_. g_. d'2 | % 39

  g,4_. r g2 | % 40
  c4_. c_. g2 | % 41
  c4_. r f,2 | % 42
  bes4^^ bes_. f4. bes8_> | % 43
  r2 r4 f4_.\mf^\markup { 
    \hspace #-7 
    \general-align #Y #CENTER \bold "To Coda"
    \general-align #Y #CENTER \musicglyph "scripts.coda" 
  } | % 44

  \carre "45"
  \repeat unfold 3 {g4_. r r d_. | } % 45 à 47
  g4_. r8 d8_>~ d4 d | % 48
  g4^^ r r2 | % 49

  R1*6 | % 50 à 55
  r2 r4 d_.\f | % 56
  \carre "57"
  bes'8_- bes_. r  bes_-a4_. a_. | % 57
  g_. g_. d2_> | % 58
  d4_. d_. g8_- d_. r fis_> | % 59

  r2 r4 d^^ | % 60
  R1*3 | % 61 à 63
  g4_.\mf r f2_>\f | % 64
  \carre "65"
  bes,4_. bes_. f'4. bes,8_> | % 65
  R1*7 | % 66 à 72

  \carre "73"
  R1*8 | %73 à 80
  \carre "81"
  bes'4_.\mf r f2_> | % 81
  bes4_. bes_. f2_> | % 82
  bes4_. r f2_> | % 83
  bes4_. r8 f_>~ f4 f_. | % 84

  bes4_.\mf r f2_> | % 85
  bes4_. bes_. f2_> | % 86
  bes4_. r f2_> | % 87
  bes4_. r8 d^>~ d2^\markup { 
    \hspace #-7 
    \general-align #Y #CENTER \bold "D.S. Al Coda"
  } \bar "||" % 88

   bes4_.\f^\markup { 
    \hspace #-7
    \general-align #Y #CENTER \musicglyph "scripts.coda" 
    \general-align #Y #CENTER \bold "Coda"
  } r f2_> | % 89
  bes4_. bes_. f2_> | % 90
  bes4_. r f2_> | % 91
  bes4_. r8 f_>~ f4 f_. | % 92

  bes4_.\mf r f2_> | % 93
  bes4_. bes_. f2_> | % 94
  bes4_. r f2_> | % 95
  bes4_. r8 d^>~ d2 | % 96
  g,4^^ r4 r2 \bar "|."

%{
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


  \once \override Score.RehearsalMark.break-align-symbols = #'(clef)
  \once \override Score.RehearsalMark.self-alignment-X = #LEFT
  \once \override Score.RehearsalMark.break-visibility = #all-visible
  \mark \markup { \musicglyph "scripts.coda" \bold " Coda" }
  g'4-- b!-- c--  b! -- | % 46
  f1->\sfp\< \bar "||" % 47
  r4\!^\markup { \bold "Slower" } bes,?2->\f\< bes4 | % 48
  es1\fermata\ff | % 49
  \gros_marcato_style
  es4\marcato r4 r2 \bar "|." % 50
 %}
}


% The score definition
\score {
    \new Staff = "P1"
      <<
        \transpose c d {\Tuba}
        \sauts
      >>
  }
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 100 }
