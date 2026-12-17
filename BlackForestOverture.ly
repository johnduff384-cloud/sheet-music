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


sauts = { % Impose une structure à 5 mesures par ligne.
  \repeat unfold 2 { s1*8 \break }
  s1 s2 s2.  s1*5 \break
  s1*9 \break
  s1*6 \break
  s1*8 \break
  s1*12 \break
  \repeat unfold 2 { s1*7 \break }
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
  % ---------------------------------------

  \textMark \markup {
  \vcenter \musicglyph "scripts.coda"
  \hspace #0.5
  \vcenter \bold "Coda"
  }

   r1 | % 66
 %{ f_. r8 bes,(_> bes4) d_.| % 02
  es_. es_- aes_. aes _- | % 03
  es8^^ r r4 r2 | % 04
  \carre "5"
  es4_.\mf r bes_. r | % 05
 
  es_. es_. f_. g_. | % 06
  aes_. r es_. r | % 07
  aes_. aes_. g_. f_. | % 08
  es_. r es_. r | % 09
  c_. r  d_. e_. |  % 10


  f_. r f_.r | % 11
  bes_. aes_. g_. f_. | % 12
  \carre "13"
  es4_. r bes_. r | % 13
  es_. es_. f_. g_. | % 14
  aes_. r es_. r |  % 15


  a_. r a_. r | % 16
  bes_. r c_. r | % 17
  f,_. r bes,_. d_. | % 18
  es-. r aes_. aes_- | % 19
  es8_. r r4 r2 | % 20


  \carre "21"
  \repeat unfold 2 { f4_. r bes,_. r | } | % 21 e 22
  es_. r bes_. r | % 23
  es_. r g_. ges_. | % 24
  \repeat unfold 2 { f4_. r bes,_. r | } | % 25 e 26


  es_. r bes_. r | % 27
  es_. es_. f_. g_. | % 28
  \carre "29" aes_.\f r es_. r | % 29
  aes_. aes_. g_. f_. | % 30


  es_. r bes'_. r | % 31
  f_. r f_. r | % 32
  c4^^\f r r2 | % 33
  c4^^ r r2 | % 34
  f4^^ r r2 | % 35


  f4^^ r8 bes(_>\> bes4) bes,_. | % 36
  \carre "37"
  es_.\mf r g_. r | % 37
  \repeat unfold 2 { c,_. r g'_. r | } % 38 et 39
  c,_. c_.\< d_. e_. | % 40


  \carre "41"
  f_.\f r f_. r | % 41
  bes_. r bes_. r | % 42
  es,_. r c_. r | % 43
  f_. r bes,_. r | % 44
  es_. es_- aes_. aes_- | % 45


  es8^^ bes4._>\mf c4_. es_. | % 46
  \carre "47"
  r g2_> fis4_. | % 47
  g_. f8( es~ es4) es_. | % 48
  f_. es_. f_. es_. | % 49
  f_. es8( c~ c4) bes_. | % 50


  es_. r8 bes_- es_- g_> r c_>~| % 51
  c4 bes_. aes_.  g8( f~ | % 52
  f2) f2(\< | % 53
  bes,8^^\f) r r4 r2 | % 54
  \carre "55"
  \repeat unfold 2 { es4_. r8 g_>~g4 bes_. |  }  % 55 et 56


  aes,4_. r8 c_>~c4 es_. | % 57
  a,4_. r8 c_>~c4 es_. | % 58
  es_. r c_. r | % 59


  f4_. r8 bes,_>~bes4 d_. | % 60
  es_. es_- aes_. aes_- | % 61
  es8_. r r4 r2 | % 62
  \carre "63"
  es4_. r c_. r | % 63
  f4_. r8 bes,_>~bes4 d_. | % 64


  es_. es_- aes_. aes_- | % 65
  es8_. r r4 r2 | % 66
   r2 f_>~| % 67
   f f_> | % 68
   bes,_> bes_> | % 69
   bes4 bes c d | % 70


   \carre "71"
   es\f g aes bes | % 71
   \repeat unfold 2 {aes c, des d! | % 72 à 75
   es g aes bes }


   aes4. aes8_> r2 | % 76
   bes4_.\mf r c_. r | % 77
   f,_. r8 bes_>~\< bes4 d,_. | % 78
   es^^\f c'8_- bes_> r ges_- f4_. | % 79
   es^^ r es^^ r \bar "|." % 80


 %}
}




% The score definition
\score {
    \new Staff = "P1"
     
      <<
           \transpose c c {\Tuba}
           \sauts
      >>
        }




  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 88 }

