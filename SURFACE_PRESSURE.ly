\version "2.26.0"

  #(set-global-staff-size 20) % Taille globale de la partition, defaut : 20

\header {

  "id: software" = copisteria
    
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

% Déclarations globales (en dehors de tout bloc { ... })
sffz = #(make-dynamic-script "sffz")

% 1. Déclaration de la variable contenant les 3 réglages
%{grosMarcatoStyle  = {
  \override Script.direction = #UP
  \once \override Script.outside-staff-priority = #450
  \once \override Script.staff-padding = #1.5
  \once \override Script.font-size = #3
  
}
%}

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

  tempoEquiv = #(define-music-function (texte durA durB) (markup? ly:duration? ly:duration?)
  #{
    \tempo \markup \bold \concat {
      #texte
      " ("
      \smaller \general-align #Y #DOWN \note #durA #UP
      " = "
      \smaller \general-align #Y #DOWN \note #durB #UP
      ")"
    }
  #})

\layout {
  \context {
    \Score
    % Ligne supprimée : NonMusicalPaperColumn.line-break-permission = ##f
    \override TextScript.padding = #2 % Espace entre la portée et le texte au dessus
    
    % Décommentez la ligne suivante pour ajuster la densité (1.2 par défaut) :
    % \override SpacingSpanner.spacing-increment = #1.0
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
                   '(moveto -0.62 0.0   ; Bas gauche extérieur (largeur totale)
                     lineto -0.04 1.5  ; Sommet gauche (pointe supérieure)
                     lineto  0.05 1.5  ; Sommet droit (épaisseur de la pointe)
                     lineto  0.62 0.0   ; Bas droite extérieur
                     lineto  0.37 0.0   ; Bas droite intérieur -> branche droite ÉPAISSE (0.25)
                     lineto  -0.05 1.11  ; Creux intérieur du V
                     lineto -0.48 0.0   ; Bas gauche intérieur -> branche gauche FINE (0.14)
                     closepath)
                   0.02  ; Léger lissage des angles (0 = angles ultra-piquants)
                   1 1 #t)))))) % #t = remplit la forme en noir
  }
}
Tuba = \relative c, { 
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
  \override MultiMeasureRest.expand-limit = #1

  \override DynamicLineSpanner.staff-padding = #4 % Ecart note - nuance
  \override Script.padding = #0.6 % Ecarte les points des staccati.

  g'8_\sffz^^ r r4 r2 | % 01
  \time 2/4
  r2 | % 02
  \time 4/4

  g8\sffz^^ r r4 r2 | % 03
  \carre "4"
  g8_.\mf r r g_. r4 r8 g_. | % 04
  f_. r r f_. es_. r r4 | \break % 05

  \barNumberCheck #06
  r1 | % 06
  g8_. r r g_. r4 r8 g_. | % 07
  f_. r r f_. es_. r r4 | % 08
  r2 r8 d(_> d16) fis8._> | % 09
  g8_. r r g_. r4 r8 g_. | % 10
  f_. r r f_. es_. r r4 | % 11
  d8_. r r d_. d_. r r4 | % 12
  fis8_. r r fis_. r d(_> d16) fis8._> | \break % 13

  \barNumberCheck #14
  \carre "14"
  % Affiche : Driving (croche = noire)
  \tempoEquiv "   Driving" 8 4

  g4\f^^ r8 g_> r4 g_- | % 14
  g4_. r8 g_> r4 g_- | % 15
  f4_. r8 f_> r4 f_- | % 16
  ees4_. r8 es_> r4 es_- | % 17
  
  g4_. r8 g_> r4 g_- | % 18
  g4_. r8 g_> r4 g_- | % 19
  f4_. r8 f_> r4 f_- | % 20
  ees4_. r8 es_> r4 es_- | % 21

  \carre "22"
  g4^^ r8 g_> r4 g_- | % 22
  g4_. r8 g_> r4 g_- | % 23
  f4_. r8 f_> r4 f_- | % 24
  es4_. r8 es_> r4 es_- | % 25

  d4_.\mf\< r r d_- | % 26
  d4_. r r d_- | % 27

  fis4_. r r fis_- | % 28
  fis_. d(_>\f d8) fis4.(_> | \break % 29
  \carre "30"
   % Affiche : Hip Hop (noire = croche)
  \tempoEquiv "    Hip Hop" 4 8
  g8) r r4 r2 | % 30
  R1*2 | % 31 et 32
  r2 r4 fis(_>\f \bar "||" % 33
  \carre "34"
  % Affiche : Driving (croche = noire)
  \tempoEquiv "   Driving" 8 4
  g8) r g r g r g r | % 34
  g r g r g^\marcato f4._>| % 35
  es8 r es r es r es r | % 36
  es r es r es^^ g4._>| % 37
  bes8 r bes r f r f r | % 38
  d r d r bes r bes r | % 39
  d r d r d r d r | % 40
  fis r fis r fis r fis r | % 41
  d\fp\<^^ r d^^ r d^^ r d^^ r | % 42
  d^^ r d^^ r d^^ d^^ d^^ d^^ | % 43
  g4^^\ff g^^ r2 \bar "|." % 44


  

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

  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 88 }






