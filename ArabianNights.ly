\version "2.26.0"

\header {
  
  % Au centre : petit titre en haut, gros titre juste en dessous
  dedication = \markup \column {
    \fontsize #-0.5 "From ALADDIN"
    \vspace #0.5 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  }
  title = \markup \column {
    \fontsize #2 "ARABIAN NIGHTS"
    \vspace #2.5 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  }

  % À gauche
  poet = "Tuba Sib"

  % À droite sur 3 lignes (uniquement via composer)
  composer = \markup \fontsize #-2 \override #'(baseline-skip . 2.2) \right-column {
    \bold "Music by ALAN MENKEN"
    \bold "Lyrics by HOWARD ASHMAN"
    \italic "Arranged by JOHNNIE VINSON"
  }
}

\paper {
  ragged-bottom = ##f       % Étire toutes les pages complètes (déjà actif par défaut)
  ragged-last-bottom = ##f  % Étire aussi la dernière page jusqu'en bas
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
    \once \override Score.RehearsalMark.padding = #2
    \mark \markup
      \override #'(thickness . 0.6)
      \override #'(box-padding . 0.5) % <-- Marge intérieure du carré (défaut : 0.2)
      \box \fontsize #-2 #texte
  #})

% 3. Déclaration de la variable contenant les notes
Tuba_en_Ut = {

\clef bass               % Clé de Fa
  \key f \major            % Fa majeur (1 bémol : Si bémol)
  \numericTimeSignature    % Force l'affichage en chiffres (4/4 au lieu de C)
  \time 4/4                % Mesure à 4 temps
   % La grave normal (a,) + La à l'octave au-dessus en plus petit (\tweak font-size #-3 a)
  \relative c {

    % Ajuste l'espace entre Nb dans cadre et portée.
    \override Score.RehearsalMark.padding = #1.5

    % Taille et espacement des nuances
    \override DynamicText.font-size = #-2
    \override DynamicLineSpanner.staff-padding = #4

    % Éloigne les cadres de reprise de la portée (défaut : ~1.5)
    \override Score.VoltaBracketSpanner.padding = #1
    \override Score.VoltaBracket.edge-height = #'(3 . 3) % <-- (patte gauche . patte droite)
    

    <a, \tweak font-size #-3 a'>1\f^\markup \override #'(baseline-skip . 2.2) \left-column {
    \bold "Mysteriuosly"
    \italic \small "Small note opt."
    } | % 1
    d2 d4 d | % 2
    f2 bes4 a | % 3
    d,\> r a' r | % 4
    d,\mf r a' r | % 5
    d, r a' r | % 6
    d,\> r a' r | \break % 7

  \repeat volta 2 {
    % Syntaxe valide pour aligner à gauche de la barre de mesure :
    \once \override Score.RehearsalMark.self-alignment-X = #RIGHT
    \carre "8"
    d,\mp r a' r | % 8
    d, r a' r | % 9
    \barNumberCheck #10
    d, r a' r | % 10
    d, r a' r | % 11
    f r c r | % 12
    f r c r | % 13
    a' r a r | \break % 14

    d, r a' d,8--\mf e-- | % 15
    \carre "16"
    f4 d8-- e-- f4 d8-- e-- | % 16
    f4 d8-- e-- f4 d8-- e-- | % 17
    f4 d8-- e-- f4 d | % 18
    a'4\> a2 a4 | % 19
    \barNumberCheck #20
    d,\mp r a' r | \break % 20

    d, r a' r | % 21
    a r a r | % 22
    d,\< a'8-. a-. d,4 a' | % 23
    \gros_marcato_style d,8^\marcato\! r <a \tweak font-size #-3 a'>2.->\f  % 24
    \carre "25"
    d4\mf a'8-. a-. d,4 a' | % 25
    f r c r | % 26
    d4 a'8-. a-. d,4 a' | \break % 27

    f r c r | % 28
    d r a' r | % 29
    \barNumberCheck #30
    d, r bes' r | % 30
    d r a r | % 29
    \gros_marcato_style a8^\marcato\! r <a, \tweak font-size #-3 a'>2.->\f  % 32
    \carre "33"
    d4\mf a'8-. a-. d,4 a' | % 33
    f r c r | \break % 34

    d4 a'8-. a-. d,4 a' | % 35
    f r c r | % 36
    d r a' r | % 37
    d, r bes' a | % 38
   
    \alternative {
      \volta 1 {
        % 3. Texte personnalisé décalé (X = droite . Y = bas)
        \once \override Score.VoltaBracket.text = \markup \translate #'(0.5 . -0.6) "1. Optional repeat"
         d, r a' r | % 39
        \barNumberCheck #40
        d, r a' r | \break % 40

        d, r a' r | % 41
        d,\> r a' r \bar ":|." % 42
        }

      \volta 2 {
        \tweak text \markup \translate #'(0.5 . -0.6) "2. Suite"
        d,\!  r a' r | % 43
        }
    } 
    
  }
  d,\< r a' r | % 44
  d, a'8-. a-. bes4-. \gros_marcato_style a^\marcato | % 45
  \gros_marcato_style d,\ff^\marcato r r2 \bar "|." % 46 et fin
  }
}

%% Exemple de musique pour tester le rendu
\score {
  \transpose c d {\Tuba_en_Ut }
  }
