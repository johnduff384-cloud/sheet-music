\version "2.26.0"

  #(set-global-staff-size 20) % Taille globale de la partition, defaut : 20

\header {
    
  % Au centre : petit titre en haut, gros titre juste en dessous
  dedication = \markup \column {
    \fontsize #-0.4 \bold { "From ENCANTO" }
    \vspace #0.5 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  }
  title = \markup \column {
    \fontsize #2.5 "SURFACE PRESSURE"
    \vspace #0.5
  }

   %subtitle = "(Ernesto de la CRUZ)"

  % À gauche
 % poet = \markup \fontsize #-0.5 \override #'(baseline-skip . 2) \left-column {
    %\bold "PART 5"
    poet = \markup \fontsize #-0.5 \bold { "Tuba Si" \flat }
 % }


  % À droite sur 3 lignes (uniquement via composer)
  composer = \markup \fontsize #0 \override #'(baseline-skip . 2.2) \right-column {
    \bold "Music and lyrics by"
    \bold "LIN-MANUEL MIRANDA"
    \italic"Arranged by Paul MURTHA"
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

% Déclarations globales (en dehors de tout bloc { ... })
sffz = #(make-dynamic-script "sffz")

% 1. Déclaration de la variable contenant les 3 réglages
grosMarcatoStyle  = {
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
    
   % Aplatit réellement la courbe (défaut : 1.0 -> passez à 0.4 ou 0.5)
    \override Tie.details.height-limit = #0.4
    % Rapproche les pointes de la liaison des têtes de notes
    \override Tie.details.note-head-gap = #2.1
    % Réduit l'écartement vertical par rapport à l'axe de la note
    \override Tie.details.outer-tie-vertical-distance-symmetry-penalty-factor = #-3

    \override NonMusicalPaperColumn.line-break-permission = ##f
    \override TextScript.padding = #2 % Espace entre la portée et le texte au dessus
  }
}
Tuba = \relative c, { %\transpose c c {
  \override Staff.Clef.full-size-change = ##t
  \clef bass
  \key bes \major
  \numericTimeSignature % Remplace le "C" par "4/4"
  \time 4/4
  \override Score.MetronomeMark.padding = #2
  \tempo \markup \fontsize #-0.5 \left-column {
    \line { \smaller \general-align #Y #DOWN \note {4} #UP "= 88" }
    \italic "With Determination"
  }

  \compressEmptyMeasures % Regroupe les mesures vides consécutives
  \autoBeamOn

  \override DynamicLineSpanner.staff-padding = #5 % Ecart note - nuance
  \override Script.padding = #0.6 % Ecarte les points des staccati.

  \grosMarcatoStyle 
  g'8_\sffz^\marcato r r4 r2 | % 01
  \time 2/4
  r2 | % 02
  \time 4/4
  \grosMarcatoStyle 
  g8\sffz^\marcato r r4 r2 | % 03
  \carre "4"
  g8_.\mf r r g_. r4 r8 g_. | % 04
  f_. r r f_. es_. r r4 | \break % 05

  \barNumberCheck #06
  r1 | % 06
  g8_. r r g_. r4 r8 g_. | % 07
  f_. r r f_. es_. r r4 | % 08

  \bar "|."

  %{aes'1\f | % 01
    g4\> b! c2 | % 02
    bes4\mf bes2 bes4 | % 03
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
    b^\marcato r r8 bes,-.\mf c-. d-. | \break % 32

    \barNumberCheck #33
    es4_. bes'_. es,_. bes'_. | % 33
    b_. f_. b_. f_. | % 34
    es_. bes'_. es,_. bes'_. | % 35
    bes_. bes_. es,_. es_. | % 36
    <<
      {aes_. es_. aes_. es_.} % 37
      { s2... s16^\markup { \right-align \concat { \bold "To Coda " \musicglyph "scripts.coda" } } }
    >> | \break

    \barNumberCheck #38
    g4_. b_. c_. ges_. | % 38
    f4. f8 f4. f8 | % 39
    \gros_marcato_style
    bes4^\marcato r bes,8_. bes_. c_. d_. |  % 40
    es4-. bes2._> | % 41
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
    g'4_- b!_- c_-  b! _- | % 46
    f1->\sfp\< \bar "||" % 47
    r4\!^\markup { \bold "Slower" } bes,2->\f\< bes4 | % 48
    es1\fermata\ff | % 49
    \gros_marcato_style
    es4\marcato r4 r2 \bar "|." % 50
  %}
  
}

% The score definition
\score {
    \new Staff = "P1"
      
           \transpose c c {\Tuba}
        }
  }
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 100 }






