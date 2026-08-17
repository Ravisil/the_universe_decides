import 'package:flutter_test/flutter_test.dart';
import 'package:oraculo_cigano/numerology/numerology.dart';

void main() {
  group('letterValue', () {
    test('follows the Pythagorean A-I / J-R / S-Z cycles', () {
      expect(letterValue('A'), 1);
      expect(letterValue('I'), 9);
      expect(letterValue('J'), 1);
      expect(letterValue('R'), 9);
      expect(letterValue('S'), 1);
      expect(letterValue('Z'), 8);
    });

    test('folds accents onto the base letter', () {
      expect(letterValue('Á'), letterValue('A'));
      expect(letterValue('É'), letterValue('E'));
      expect(letterValue('Ç'), letterValue('C'));
      expect(letterValue('Õ'), letterValue('O'));
    });

    test('ignores anything that is not a letter', () {
      expect(letterValue(' '), 0);
      expect(letterValue('-'), 0);
      expect(letterValue('7'), 0);
    });
  });

  group('nameLetters', () {
    test('keeps only folded letters', () {
      expect(nameLetters('José da Silva-Ávila'), 'JOSEDASILVAAVILA');
    });

    test('is empty for input with no letters', () {
      expect(nameLetters('  42 !! '), '');
    });
  });

  group('vowel and consonant split', () {
    test('covers every letter exactly once', () {
      const name = 'Maria Padilha';
      expect(vowelSum(name) + consonantSum(name), nameSum(name));
    });

    test('treats Y as a consonant', () {
      expect(isVowel('Y'), isFalse);
      expect(consonantSum('Y'), letterValue('Y'));
      expect(vowelSum('Y'), 0);
    });

    test('counts accented vowels as vowels', () {
      expect(isVowel('Á'), isTrue);
      expect(vowelSum('Á'), letterValue('A'));
    });
  });

  group('reduceToDigit', () {
    test('reduces to a single digit', () {
      expect(reduceToDigit(1), 1);
      expect(reduceToDigit(9), 9);
      expect(reduceToDigit(10), 1);
      expect(reduceToDigit(38), 11); // 3+8 = 11, a master number, so it stops
      expect(reduceToDigit(39), 3); // 3+9 = 12 -> 1+2 = 3
    });

    test('preserves the master numbers 11 and 22', () {
      expect(reduceToDigit(11), 11);
      expect(reduceToDigit(22), 22);
      expect(reduceToDigit(29), 11); // 2+9 = 11
      expect(reduceToDigit(40), 4);
    });

    test('returns 0 for non-positive input', () {
      expect(reduceToDigit(0), 0);
      expect(reduceToDigit(-5), 0);
    });
  });

  group('reduceToDeck', () {
    // The manual's worked example reads: "Ex: 17+20+15+24= 66. Neste caso
    // soma-se a seguir 6+6=12". The reduction it demonstrates is right, but the
    // addition is not: 17+20+15+24 is 76, not 66. The app implements the stated
    // rule, so those four cards reduce to 13 and not to the manual's 12.
    test('reduces 66 the way the manual demonstrates', () {
      expect(reduceToDeck(66), 12); // 6+6
    });

    test('reduces the manual example cards by their real sum', () {
      expect(17 + 20 + 15 + 24, 76);
      expect(reduceToDeck(76), 13); // 7+6
    });

    test('leaves values already within 1..36 alone', () {
      for (var i = 1; i <= 36; i++) {
        expect(reduceToDeck(i), i);
      }
    });

    test('always lands on a real card for any plausible sum', () {
      // The largest a 13-card spread can sum to.
      for (var value = 1; value <= 36 * 13; value++) {
        final reduced = reduceToDeck(value);
        expect(reduced, inInclusiveRange(1, kDeckSize));
      }
    });
  });

  group('synthesisCard', () {
    test('sums the drawn cards and reduces them', () {
      expect(synthesisCard([17, 20, 15, 24]), 13); // 76 -> 7+6
    });

    test('never leaves the deck', () {
      expect(synthesisCard([36, 35, 34, 33]), inInclusiveRange(1, kDeckSize));
      expect(synthesisCard([1, 2, 3, 4]), 10);
    });
  });

  group('profileFor', () {
    final querent = Querent(
      birthName: 'Maria Padilha',
      fullName: 'Maria Padilha',
      birthDate: DateTime(1990, 7, 12),
    );

    test('produces a card inside the deck', () {
      final profile = profileFor(querent);
      expect(profile.birthCard, inInclusiveRange(1, kDeckSize));
    });

    test('produces a cut inside 0..35', () {
      final profile = profileFor(querent);
      expect(profile.cutIndex, inInclusiveRange(0, kDeckSize - 1));
    });

    test('is deterministic for the same input', () {
      expect(profileFor(querent).birthCard, profileFor(querent).birthCard);
      expect(profileFor(querent).cutIndex, profileFor(querent).cutIndex);
    });

    test('keeps the raw sums so the arithmetic can be shown', () {
      final profile = profileFor(querent);
      expect(profile.expressionRaw, nameSum('Maria Padilha'));
      expect(profile.lifePathRaw, birthDateSum(DateTime(1990, 7, 12)));
      expect(profile.soulRaw, vowelSum('Maria Padilha'));
      expect(profile.personalityRaw, consonantSum('Maria Padilha'));
    });

    test('a different birth date moves the cut', () {
      final other = Querent(
        birthName: querent.birthName,
        fullName: querent.fullName,
        birthDate: DateTime(1991, 7, 12),
      );
      expect(profileFor(other).cutIndex, isNot(profileFor(querent).cutIndex));
    });

    test('an incomplete querent yields the empty profile', () {
      final blank = Querent(
        birthName: '   ',
        fullName: 'Alguém',
        birthDate: DateTime(1990, 1, 1),
      );
      expect(blank.isComplete, isFalse);
      expect(profileFor(blank).isEmpty, isTrue);
    });
  });
}
