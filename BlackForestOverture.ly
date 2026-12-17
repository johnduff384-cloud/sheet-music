\version "2.26.0"




  #(set-global-staff-size 20) % Taille globale de la partition, defaut : 20




\header {


  "id: software" = copisteria
   
  % Au centre : petit titre en haut, gros titre juste en dessous
  dedication = \markup \column {
    \fontsize #-0.4 \bold { "From THE JUNGLE BOOK" }
    \vspace #0.5 % <-- Ajustez ce chiffre pour plus ou moins d'espace
  }
  title = \markup \column {
    \fontsize #2.5 "THE BARE NECESSITIES"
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
    \bold "Words and Music by"
    \bold "TERRY GILKYSON"
    \italic"Arranged by Paul MURTHA"
  }
}




% Déclarations globales (en dehors de tout bloc { ... })
sffz = #(make-dynamic-script "sffz")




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
  \repeat unfold 3 { s1*8 \break }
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
  \line {
    \italic "DIXIELAND SWING"
    "("
    \smaller \rhythm { 8[ 8] }
    "="
    \smaller \rhythm { \tuplet 3/2 { 4 8 } }
    ")"
  }
}




  \compressEmptyMeasures % Regroupe les mesures vides consécutives
  \autoBeamOn
  \override MultiMeasureRest.expand-limit = #1




  \override DynamicLineSpanner.staff-padding = #4 % Ecart note - nuance
  \override Script.padding = #0.6 % Ecarte les points des staccati.


  es4_.\f r c_. r | % 01


  % --- Création de la coupure visuelle ---
  \cadenzaOn
  \stopStaff
  s2 % Espace vide entre les deux morceaux de portée (ajustez s4, s2 ou s1)
  \startStaff
  \cadenzaOff
  % ---------------------------------------

  \codaMark \default % Affiche le symbole Coda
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

