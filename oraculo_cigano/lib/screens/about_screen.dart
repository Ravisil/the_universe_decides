import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/ritual_widgets.dart';

/// Explains exactly how the app decides, because an oracle app that hides its
/// mechanism is asking for trust it has not earned.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        title: const Text('Como funciona'),
      ),
      body: RitualBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: const [
              RitualPanel(
                title: 'De onde vem o sorteio',
                accent: AppColors.sage,
                child: Text(
                  'Cada tiragem começa com um pedido ao RANDOM.ORG, que gera '
                  'aleatoriedade a partir de ruído atmosférico — não de um '
                  'algoritmo. O app pede uma permutação completa de 1 a 36 '
                  '(/sequences/), ou seja, o baralho inteiro embaralhado numa '
                  'única requisição.\n\n'
                  'Isso resolve um problema real: sortear cinco números '
                  'independentes pode repetir a mesma carta, o que é '
                  'impossível num baralho físico. Uma permutação garante '
                  'cartas distintas.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ),
              SizedBox(height: 14),
              RitualPanel(
                title: 'Quando a internet falha',
                accent: AppColors.warning,
                child: Text(
                  'Se o RANDOM.ORG não responder — fora do ar, sem rede, '
                  'tempo esgotado, cota de IP atingida ou resposta '
                  'malformada — o app embaralha localmente, com Fisher-Yates '
                  'sobre um gerador seguro, e avisa em cima da tiragem.\n\n'
                  'Uma leitura feita com aleatoriedade local nunca é '
                  'apresentada como se viesse do RANDOM.ORG.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ),
              SizedBox(height: 14),
              RitualPanel(
                title: 'Onde entra a matemática',
                accent: AppColors.gold,
                child: Text(
                  'O RANDOM.ORG embaralha. O consulente corta.\n\n'
                  'O corte vem da numerologia pitagórica: cada letra vale de '
                  '1 a 9 (A–I, J–R, S–Z), e o app soma as letras do nome de '
                  'nascimento (Expressão), suas vogais (Motivação), as '
                  'consoantes do nome em uso (Impressão) e os dígitos da data '
                  'de nascimento (Caminho de Vida). A soma, módulo 36, é o '
                  'ponto onde o baralho é cortado.\n\n'
                  'Girar uma permutação aleatória por um número fixo continua '
                  'dando uma permutação aleatória, então o corte não melhora '
                  'nem piora o sorteio — igual a cortar um baralho já '
                  'embaralhado. Ele garante que duas pessoas diferentes '
                  'recebam cartas diferentes do mesmo embaralhamento.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ),
              SizedBox(height: 14),
              RitualPanel(
                title: 'A Síntese e a Carta de Nascimento',
                child: Text(
                  'Duas cartas do app não são sorteadas — são calculadas, '
                  'seguindo a regra do próprio manual do baralho: soma-se os '
                  'valores e, se o resultado passar de 36, somam-se os '
                  'algarismos. Por exemplo, 66 vira 6+6 = 12.\n\n'
                  'Uma observação: o exemplo impresso no manual traz '
                  '"17+20+15+24 = 66", mas essa soma é 76, que reduz para '
                  '7+6 = 13. O app segue a regra descrita, não o total '
                  'digitado errado.\n\n'
                  'A Síntese da Mandala Cigana sai da soma das outras quatro '
                  'cartas. A Carta de Nascimento sai do seu nome somado à sua '
                  'data — e por isso é fixa: pedir entropia para ela seria '
                  'desonesto, já que a resposta não muda desde que você '
                  'nasceu.\n\n'
                  'A Síntese pode cair sobre uma carta que já está na mesa. '
                  'A tradição lê isso como reforço daquela carta, não como '
                  'erro.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ),
              SizedBox(height: 14),
              RitualPanel(
                title: 'Seus dados',
                child: Text(
                  'Nome e data de nascimento ficam apenas neste aparelho, em '
                  'armazenamento local. Não há conta, não há servidor, nada é '
                  'enviado para fora. O único pedido de rede que o app faz é '
                  'ao RANDOM.ORG, e ele não carrega nenhum dado seu — só '
                  'pergunta por números.',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    height: 1.55,
                  ),
                ),
              ),
              SizedBox(height: 14),
              RitualPanel(
                title: 'Sobre o conteúdo',
                child: Text(
                  'Os significados, correspondências com o baralho comum, '
                  'associações de Orixás e os métodos de tiragem vêm do '
                  'material de estudo do Baralho Cigano compilado por MHMS '
                  '(2010). Este app é uma ferramenta de estudo e apoio à '
                  'leitura, não um substituto para a consulta com um '
                  'cartomante ou para a orientação espiritual de um '
                  'terreiro.',
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
