\version "2.26.0"

  #(set-global-staff-size 18) % Taille globale de la partition, defaut : 20

\header {

  "id: software" = copisteria
   
  % Au centre : petit titre en haut, gros titre juste en dessous
  %{dedication = \markup \column {
    \fontsize #-0.4 \bold { "From THE JUNGLE BOOK" }
    \vspace #0.5 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  } %}
  title = \markup \column {
    \fontsize #2.5 "BLACK FOREST OVERTURE"
    \vspace #1.5
  }

   %subtitle = "(Ernesto de la CRUZ)"

  % À gauche
 poet = \markup \fontsize #-0.5 \override #'(baseline-skip . 2) \left-column {
    \bold "PART 5"
    \fontsize #-0.5 \bold { "Tuba Si b" }
  }

  % À droite sur 3 lignes (uniquement via composer)
  composer = \markup \fontsize #0 \override #'(baseline-skip . 2.2) \right-column {
    \bold "MICHAEL SWEENEY"
    \bold ""
    \italic""
  }
}

% Déclarations globales (en dehors de tout bloc { ... })
  sffz = #(make-dynamic-script "sffz")
  % 1. Définir le texte comme une nuance (avant la musique)
  mpGradCresc = #(make-dynamic-script
  (markup #:dynamic "             mp" #:normal-text #:italic "  grad. cresc."))

  mpSub = #(make-dynamic-script
  (markup #:dynamic "mp" #:normal-text #:italic "sub."))

  fRit = #(make-dynamic-script
  (markup #:dynamic "      f " #:normal-text #:italic "rit."))

  sub = #(make-dynamic-script
    (markup #:normal-text #:italic "sub."))

  rit = #(make-dynamic-script
    (markup #:normal-text #:italic "rit."))


\paper {
  ragged-bottom = ##f       % Étire toutes les pages complètes (déjà actif par défaut)
  ragged-last-bottom = ##f  % Étire aussi la dernière page jusqu'en bas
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
    \override TextScript.padding = #1 % Espace entre la portée et le texte au dessus
   
    % Réduit la taille de toutes les nuances
    \override DynamicText.font-size = #-2

    % Reduit la taille des textes sous la portée.
    \override TextScript.font-size = #-2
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
  \repeat unfold 2 { s1*8 \break } % Mesures 1 à 16
  s1 s2 s2. s1*5 \break            % Mesures 17 à 24
  s1*9 \break                      % Mesures 25 à 33
  s1*6 \break                      % Mesures 34 à 39
  s1*8 \break                      % Mesures 40 à 47
  s1*12 \break                     % Mesures 48 à 59
  s1*6 s2 s1*4 \break              % Mesures 63 à 69 + espace Coda (s2) + Mesures 66 à 72
  s1*9				   % Mesures 70 à 78
}



Tuba = \relative c, {
  \override Staff.Clef.full-size-change = ##t
  \clef bass
  \key es \major
  \numericTimeSignature % Remplace le "C" par "4/4"
  \time 4/4
  \override Score.MetronomeMark.padding = #2
  \tempo \markup \fontsize #-0.5 \left-column {
  \line { \smaller \general-align #Y #DOWN \note {2} #UP "= 86" }
  \line { \italic "Intensely" }
  }

  \compressEmptyMeasures % Regroupe les mesures vides consécutives
  \autoBeamOn
  \override MultiMeasureRest.expand-limit = #1

  \override DynamicLineSpanner.staff-padding = #4 % Ecart note - nuance
  \override Script.padding = #0.6 % Ecarte les points des staccati.

  f1\p~ | % 01
  f | % 02
  des\<~ | % 03
  des | % 04
  f1\mpGradCresc~ | % 05
  f | % 06
  des~ | % 07
  des | % 08

  \carre "9"
  r2^\markup { \bold "Boldly" } es_>\ff | % 09
  des_> g_> | % 10
  f1_>\fp\< | % 11
  f8\ff r r4 r2 | % 12
  r2 es_> | % 13
  des_> g_> | % 14
  a1_>\fp\< | % 15
  c | % 16
  r2 es,_>\ff | % 17
  \time 2/4
  c_> | % 18
  \time 3/4
  des2.\mpSub\< | % 19
  \time 4/4
  ges1\fRit \bar "||" % 20
  f_>\>~^\markup { \bold "Tempo I" } | % 21
  f | % 22

  \carre "23"
  f4_.\mp r^\markup { \bold \concat { \musicglyph "scripts.segno" } } f_. f_. | % 23
  r f_. f_. r | % 24
  f_. r f_.  f_. | % 25
  g2\p\< c, | % 26
  f\mp des | %27
  c ges' | % 28
  f bes, | % 29
  des es | % 30
  R1*3 |      % Affiche un bâton de pause de 3 mesures (en 4/4)

  c'4\mf\< c8 bes aes4 g | %34
  \carre"35"
  f4.\f f8~f4 f | % 35
  des4. des8~des4 des | % 36
  bes4. bes8~bes4 bes | % 37
  g'2 c, | % 38
  f des | % 39

  c ges' | % 40
  f bes, | % 41
  des es | % 42
  \once \override Score.RehearsalMark.self-alignment-X = #RIGHT
  \once \override Score.RehearsalMark.break-visibility = #begin-of-line-invisible
  \mark \markup { \fontsize #-3 \bold \concat { "To Coda " \musicglyph "scripts.coda" } }
  r1 | % 43
  des2.\mf des4 | % 44
  es2.\rit es4 | % 45
  bes'1 | % 46
  bes,\>\fermata | % 47
  \carre "48"
  <>^\markup { \fontsize #1 \bold "Calmly" } R1*5\! |  % 48 à 52    % Affiche un bâton de pause de 3 mesures (en 4/4)
  g'2\mf bes\> | % 53
  r2\!  r4 ges\mp( | % 54
  f1) | % 55
  r4 ges\<( f des\!) | % 56
  g2.\> r4\! | % 57
  \carre "58"
  r4 ges( f2) | %58
  d4\<( des2.) | % 59
  r4\! g2.\mf\> | % 60
  aes1\mp \bar "||" %61
  R1*4^\markup { \bold "Tempo I  D.S. al Coda" } |  % 62 à 65
  \bar "||"

  % --- Création de la coupure visuelle ---
 \cadenzaOn
  \stopStaff
  s2 % Espace vide entre les deux morceaux de portée
  
  % Force l'affichage de la clé et de l'armure identiques en milieu de ligne
  \set Staff.forceClef = ##t
  \once \override Staff.Clef.break-visibility = #all-visible
  \once \override Staff.KeySignature.break-visibility = #all-visible
  
  \startStaff
  \clef bass      % <-- Remplacez par votre clé
  \key es \major   % <-- Remplacez par votre tonalité
\cadenzaOff
\set Timing.measurePosition = #(ly:make-moment 0/4) % <-- Ligne indispensable manquante
  % ---------------------------------------

  \textMark \markup {
  \vcenter \musicglyph "scripts.coda"
  \hspace #0.5
  \vcenter \bold "Coda"
  }

  r1 | % 66
  d,1\f_> | % 67
  r1 | % 68
  des1_> | % 69
  \carre "70"
  R1*3 | % 70 à 72
  c4\f\< f f g8 aes | % 73
  bes1\ff | % 74
  g | % 75
  r4 f2.\p\<~ | % 76
  f1~ | % 77
  f8\ff r r4 r2 \bar "|." % 78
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
  % \midi { \tempo 4 = 88 }

