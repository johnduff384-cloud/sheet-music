\version "2.26.0"


  #(set-global-staff-size 19) % Taille globale de la partition, defaut : 20


\header {
   
  % Au centre : petit titre en haut, gros titre juste en dessous
  %{dedication = \markup \column {
      \fontsize #-0.8 "From Walt Disney's THE JUNGLE BOOK"
      \vspace #0.2 % <-- Ajustez ce chiffre pour plus ou moins d'espace
    }
  %}


  title = \markup \column {
    \fontsize #2.5 "APASIONADO"
    \vspace #00.5
  }


  %{subtitle = \markup \column {
    "(The Monkey Song)"
    \vspace #0.8
  }
  %}


  % À gauche
  poet = \markup \fontsize #-0.5 \override #'(baseline-skip . 2) \left-column {
    
    \vspace #0.1
    \fontsize #-0.5 \bold { "Tuba Si b" }
    \italic "Depuis Trbn en Ut"
  }




  % À droite sur 3 lignes (uniquement via composer)
  %{composer = \markup \fontsize #0 \override #'(baseline-skip . 2.2) \right-column {
    \bold "Words and Music by RICHARD M. SHERMAN"
    \vspace #0.1
    \bold "and ROBERT B. SHERMAN"
    \vspace #0.2
  }
%}


  arranger = \markup \bold "Salvatore Nogara" % S'affiche en haut à droite, sous le compositeur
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


carreTexte = #(define-music-function (texte texte-suite) (markup? markup?)
  #{
    \once \override Score.RehearsalMark.padding = #1.5
    \once \override Score.RehearsalMark.self-alignment-X = #CENTER
    \once \override Score.RehearsalMark.break-align-symbols = #'(staff-bar key-signature)
    \once \override Staff.BarLine.break-align-anchor-alignment = #CENTER
    \once \override Staff.KeySignature.break-align-anchor-alignment = #CENTER
   
    \mark \markup {
      \overlay {
        \override #'(thickness . 0.6)
        \override #'(box-padding . 0.5)
        \box \fontsize #-2 #texte
       
        \with-dimensions #'(0 . 0) #'(0 . 0) {
          \line {
            \transparent {
              \override #'(thickness . 0.6)
              \override #'(box-padding . 0.5)
              \box \fontsize #-2 #texte
            }
            \hspace #0.5
            \fontsize #-3 \concat { "\"" #texte-suite "\"" } % <-- Ajoutez \fontsize ici (ex: -2 ou -3)
          }
        }
      }
    }
  #})


  "id: software" = copisteria


\layout {
  \context {
    \Staff
    printKeyCancellation = ##t
   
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
   
    \override TextScript.padding = #2 % Espace entre la portée et le texte au dessus


    % 1. Monte le trait horizontal vers le haut (2e chiffre = hauteur verticale, ex: 2.5)
    \override VoltaBracketSpanner.extra-offset = #'(0 . 2.5)


    % 2. Rallonge les traits verticaux vers le bas (défaut : 2.0 -> mets 4.5 pour compenser la montée)
    \override VoltaBracket.edge-height = #'(4.5 . 4.5)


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

%1. LEs variables Musicales
rythmeBase = \relative c {
  g8 r r g r4 g8 r |
  g8 r r g r4 g |
}

phraseUne = {
  \rythmeBase
  \rythmeBase
  \transpose c des {\rythmeBase}
  \transpose c des {\rythmeBase}
  \rythmeBase
  \transpose c des {\rythmeBase}
  \transpose c des {\rythmeBase}
  \rythmeBase
}

phraseTrois = {
  \rythmeBase
  \transpose c des {\rythmeBase}
  \transpose c des {\rythmeBase}
  \rythmeBase
  \transpose c des {\rythmeBase}
  \transpose c des {\rythmeBase}
  \rythmeBase
}

% 2. La structure et les sauts de ligne uniquement
sauts = {
  s1*5 \break
  \repeat unfold 4 { s1*6 \break }
  s1*5 \break
  s1*9 \break
  s1*8 \break
  s1*6 \break
  s1*6 \break
  s1*5 \break
  s1*9 \break
  s1*9 \break
  s1*6 \break
  s1*6 \break
  s1*7 \break
}

% 3. On définit les nuances sur 16 mesures (avec des silences invisibles 's')
nuances = {
  s1\mf | s1*32 | % 01 à 33
  s4. s8\f s2 | % 34
  s1\mf | s1*6 | % 35 à 41
  s1\< | % 42
  s1\f | % 43
  s1*7 | % 44 à 50
  s1\mf | s1*14 | % 51 à 65
  s4. s8\f s2 | % 66
  s1\mf | s1 | % 67 et 68
  s1\f | s1*15 | % 69 à 84
  s1\mf | s1*14 | % 85 et 99
  s4. s8\f s2 | % 100
  s1*5 | % 101 à 105
}

% 4. On stocke la mélodie dans une variable
Tuba = \relative c, { % Partie de trombone en ut
  \override Staff.Clef.full-size-change = ##t
  \clef bass
  \key es \major
  %\numericTimeSignature % Remplace le "C" par "4/4"
  \time 4/4
  \override Score.MetronomeMark.padding = #2
  \tempo \markup \fontsize #-0.5 \left-column {
    \line { \smaller \general-align #Y #DOWN \note {4} #UP "= 112" }
    \italic "Tango"
  }
  \compressEmptyMeasures % Regroupe les mesures vides consécutives
  \autoBeamOn


   % Remplacez cette ligne :
  % \override DynamicLineSpanner.staff-padding = #4 % Ecart note - nuance


  % Par celle-ci (qui écarte la nuance de la NOTE grave) :
  \override DynamicLineSpanner.padding = #1.5
  \override Script.padding = #0.6 % Ecarte les points des staccati.

  \repeat unfold 2 {\phraseUne } % 01 à 32

  g'8 r r g r4 g8 r | % 33
  g8 r r c_> c_>[ c_>] c4_> \bar "||" % 34

  c2( bes) | % 35
  bes( aes) | % 36
  aes( g) | % 37
  es( g) | % 38
  c2( bes) | % 39
  bes( aes) | % 40
  aes( g) | % 41
  g1\< | % 42
  c2( bes) | % 43
  bes( aes) | % 44
  aes( g) | % 45
  g1 | % 46
  c2( bes) | % 47
  bes( aes) | % 48
  aes( g) | % 49
  g8 r r a_> a_>[ a_>] a4_> \bar "||" % 50
  \phraseTrois % 51 à 64
  g8 r r g r4 g8 r | % 65
  g8 r r g_> g_>[ g_>] g4_> \bar "||" % 66

  \key f \major


  %{
    r2. | %01
    r4. c4\f^^ c8_. | % 02
    c2._>~ | % 03
    c4. ges' | % 04
    \carre "5"


    % Partie commune avant la reprise
    \repeat volta 2 {
      f4^^ r8 c4_. r8 | % 05
      d4_. r8 e4_. r8 | % 06
      f4_.\> r8 c4_. r8 | % 07
      d4_. r8 e4_. r8 | % 08
      \carreTexte "9" "Mickey Mouse March"
      f4_.\mf r8 r4. | % 09
      d4_. r8 r4. | % 10
      g4_. r8 g4_. r8 | % 11
      c,4. c8 d e | % 12
      f4_. r8 a4._> | % 13
      bes4_. r8 g4._> | % 14


      c,4_. r8 c4_. r8 | % 15
      f4_. r8 g4._>\f \bar "||" % 16
      \carre "17"
      \key aes \major
      aes?4_.\mf r8 g4_. r8 | % 17
      f4_. r8 es4_. r8 | % 18
      d4_. r8 bes4_. r8 | % 19
      es4_. r8 es4. | % 20
      aes4_. r8 c,4 _. r8 | % 21
      des?4_. r8 bes4_. r8 | % 22
      es4_. r8 es4_. r8 | % 23
      aes4_. r8 aes4^^\f aes8^^ | % 24
      \carre "25"
      f2._>~ | % 25
      f4. aes4^^ aes8^^ | % 26


      es2._>~ |% 27
      es | % 28
      bes'\mf | % 29
      f4. e | % 30
      es!_>\< e!_> | % 31
      f4^^ r8\! f4._>\f | % 32


      \key bes \major
      \carre "33"
      bes4_. r8 f?4_. r8 | % 33
      g4_. r8 f4_. r8 | % 34
      c4_. r8 c4_. r8 | % 35
      f4_. r8  f8 g a | % 36
      bes4_. r8 d,4_. r8 | % 37
      es4_. r8 c4_. r8 | % 38
    }
    % Boîtes 1 et 2
    \alternative {
      {
        % Cadre 1 (se joue la première fois, puis renvoie au début)
        f4_. r8 f4_. r8 | % 39
        bes,4_. r8 c4._> | % 40
      }
      {
        % Cadre 2 (se joue la deuxième fois, puis continue le morceau)
        f4^^ r8 f4._>~ | % 41
      }
    }


    % suite du Morceau
    f f_> | % 42
    f_> c' | % 43
    % Deux duolets de croches dans la même mesure (4 croches au total)
    \tuplet 2/3 { bes8\> aes } \tuplet 2/3 { g f } \bar "||" % 44


    \key es \major
    \time 2/4


    \repeat volta 2 {
      \carreTexte "45" "SuperCaliFragilisticExpialidocious"
      es\mf-\tweak Y-offset #6.5 ^\markup \bold "Same Tempo" r bes' r | % 45
      es, r bes' r | % 46
      es, r e r | % 47
      f r bes, d | % 48
      \repeat unfold 3 { f r bes r | } % 49 à 51


      es d c bes | % 52
      \carre "53"
      \repeat unfold 2 { es, r bes' r | } % 53 et 54
      es, r g r | % 55
      aes g f es | % 56
      aes r a r | %57


      bes r bes r | % 58
      bes aes? g f | % 59
    }
    % Boîtes 1 et 2
    \alternative {
      { % Cadre 1 (se joue la première fois, puis renvoie au début)
        es4_- es8_. r | % 60
        es_. r e4_> | % 61
        f8 bes, c d | % 62
        es?_. r e4_> | % 63
        f8 r bes4_>\f | % 64
      }
      { % Cadre 2 (se joue la deuxième fois, puis continue le morceau)
        es,8_. r r4 | % 65      
      }
    }


    % suite du Morceau


    \repeat volta 2 {
      \carreTexte "66" "Zip-A-Dee-Doo-Dah"
    bes8\f c d es | % 66
    f e f d | % 67
      es!8. f16 g8 aes | % 68
      bes <c,_> c'>4 <c_. c'>8 | % 69
      f_.^^ r r4 | % 70


      r r8 f^^ | % 71
      bes2_> | % 72
      bes8 b c bes | % 73
      \carre "74"
      es,8 r bes' r | % 74
      es, r a r | % 75
      aes! r aes r| % 76
      g r c, r | % 77
      f r a r | % 78
      bes r c r | % 79
    }
    % Boîtes 1 et 2
    \alternative {
      { % Cadre 1 (se joue la première fois, puis renvoie au début)
        f, r bes es,^^ | % 80
        r2 | % 81
      }
      { % Cadre 2 (se joue la deuxième fois, puis continue le morceau)
        bes'8^^ r bes4_>~   | % 82
      }
    }


    % suite du Morceau
    bes bes_> | % 83


    \carre "84"
    R2*2 | % 84 et 85
    r4 r8 <\tweak font-size -3 d, d'>8\ff(   % Le ré (note du bas) est plus petit, le ré reste normal
    <\tweak font-size -3 es es'>8_.)   % Le ré (note du bas) est plus petit, le ré reste normal
      a( bes_.) e,( | % 87
    es) r r4 | % 88
    es8^^ r r4 \bar "|." % 88


  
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
  %}


}


% The score definition
\score {
    \new Staff <<
       \new Voice \transpose c c {\Tuba}
       \new Dynamics { \nuances }
       \new Devnull { \sauts } % Contexte silencieux idéal pour la structure
      >>
  }
  % To create MIDI output, uncomment the following line:
  % \midi { \tempo 4 = 100 }









