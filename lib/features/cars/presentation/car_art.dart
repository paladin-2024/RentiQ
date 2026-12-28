import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/weave.dart';
import '../domain/car.dart';

/// A drawing of the car's body type, driving on its company's cloth. Listings have no photos yet.
class CarScene extends StatelessWidget {
  const CarScene({
    super.key,
    required this.category,
    required this.cloth,
    this.height = 150,
    this.road = 26,
    this.muted = false,
  });
  final CarCategory category;
  final Cloth cloth;
  final double height;
  final double road;
  final bool muted;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: cloth.field)),
        Positioned(left: 0, right: 0, bottom: 0, height: road, child: Weave(cloth)),
        Positioned(
          left: height > 110 ? 20 : 7,
          right: height > 110 ? 20 : 7,
          bottom: road - 5,
          height: height - road - 12,
          child: Opacity(
            opacity: muted ? .45 : 1,
            child: CarDrawing(category: category, color: cloth.car),
          ),
        ),
      ],
    ),
  );
}

class CarDrawing extends StatelessWidget {
  const CarDrawing({super.key, required this.category, required this.color});
  final CarCategory category;
  final Color color;

  @override
  Widget build(BuildContext context) => SvgPicture.string(
    _drawings[category]!.replaceAll('BODY', '#${color.toARGB32().toRadixString(16).substring(2)}'),
    alignment: Alignment.bottomCenter,
    excludeFromSemantics: true,
  );
}

const _drawings = {
  CarCategory.suv: "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 86'><path fill='BODY' d='M9 62V38Q9 35 10 32L18 13Q20 8 27 8H146Q154 8 159 13L179 33L215 38Q227 40 229 50L231 61Q231 67 225 67H14Q9 67 9 62Z'/><path fill='#2B1020' d='M29 16H52V33H19L25 18Q26 16 29 16ZM58 16H96V33H58ZM102 16H145Q149 16 152 19L166 33H102Z'/><path fill='#2B1020' opacity='.18' d='M9 56H230L231 61Q231 67 225 67H14Q9 67 9 62Z'/><path stroke='#2B1020' stroke-width='1.6' fill='none' opacity='.5' d='M99 34V58M168 35V52M55 34V50'/><path fill='#2B1020' d='M105 39h10v2.6h-10zM61 39h10v2.6h-10zM34 4h110v2.4h-110z'/><path fill='#F2B632' d='M216 43Q224 44 226 50H214Z'/><g><circle cx='56' cy='67' r='18' fill='#2B1020'/><circle cx='56' cy='67' r='15' fill='#2B1020'/><circle cx='56' cy='67' r='8' fill='#F8F1F4'/><circle cx='56' cy='67' r='3' fill='#2B1020'/></g><g><circle cx='187' cy='67' r='18' fill='#2B1020'/><circle cx='187' cy='67' r='15' fill='#2B1020'/><circle cx='187' cy='67' r='8' fill='#F8F1F4'/><circle cx='187' cy='67' r='3' fill='#2B1020'/></g></svg>",
  CarCategory.sedan: "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 86'><path fill='BODY' d='M8 61L9 48Q10 43 18 42L42 40L66 23Q73 18 84 18H124Q135 18 144 23L172 40L211 44Q226 46 229 55L231 61Q231 67 225 67H14Q8 67 8 61Z'/><path fill='#2B1020' d='M76 26Q80 24 86 24H102V40H55L72 28ZM108 24H124Q133 24 140 28L159 40H108Z'/><path fill='#2B1020' opacity='.18' d='M8 58H230L231 61Q231 67 225 67H14Q8 67 8 61Z'/><path stroke='#2B1020' stroke-width='1.6' fill='none' opacity='.5' d='M105 41V60M163 42V55M52 42V54'/><path fill='#2B1020' d='M110 45h10v2.6h-10zM58 45h10v2.6h-10z'/><path fill='#F2B632' d='M213 48Q223 49 225 55H209Z'/><g><circle cx='54' cy='67' r='18' fill='#2B1020'/><circle cx='54' cy='67' r='15' fill='#2B1020'/><circle cx='54' cy='67' r='8' fill='#F8F1F4'/><circle cx='54' cy='67' r='3' fill='#2B1020'/></g><g><circle cx='186' cy='67' r='18' fill='#2B1020'/><circle cx='186' cy='67' r='15' fill='#2B1020'/><circle cx='186' cy='67' r='8' fill='#F8F1F4'/><circle cx='186' cy='67' r='3' fill='#2B1020'/></g></svg>",
  CarCategory.pickup: "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 86'><path fill='BODY' d='M8 62V37H102L111 13Q113 8 120 8H153Q161 8 165 13L181 33L215 38Q227 40 229 50L231 61Q231 67 225 67H14Q8 67 8 62Z'/><path fill='#2B1020' d='M122 16H150Q154 16 156 19L167 33H113L119 18Q120 16 122 16Z'/><path fill='#2B1020' opacity='.18' d='M8 56H230L231 61Q231 67 225 67H14Q8 67 8 62Z'/><path stroke='#2B1020' stroke-width='1.6' fill='none' opacity='.5' d='M103 38V58M168 35V52M12 42H98'/><path fill='#2B1020' d='M110 39h10v2.6h-10z'/><path fill='#F2B632' d='M216 43Q224 44 226 50H214Z'/><g><circle cx='52' cy='67' r='18' fill='#2B1020'/><circle cx='52' cy='67' r='15' fill='#2B1020'/><circle cx='52' cy='67' r='8' fill='#F8F1F4'/><circle cx='52' cy='67' r='3' fill='#2B1020'/></g><g><circle cx='187' cy='67' r='18' fill='#2B1020'/><circle cx='187' cy='67' r='15' fill='#2B1020'/><circle cx='187' cy='67' r='8' fill='#F8F1F4'/><circle cx='187' cy='67' r='3' fill='#2B1020'/></g></svg>",
  CarCategory.minibus: "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 240 86'><path fill='BODY' d='M8 61V13Q8 4 18 4H172Q185 4 193 13L214 37L225 43Q231 46 231 53V61Q231 67 225 67H14Q8 67 8 61Z'/><path fill='#2B1020' d='M20 12H58V33H20Q17 33 17 30V15Q17 12 20 12ZM64 12H104V33H64ZM110 12H148V33H110ZM154 12H171Q180 12 186 18L200 33H154Z'/><path fill='#2B1020' opacity='.18' d='M8 56H231V61Q231 67 225 67H14Q8 67 8 61Z'/><path stroke='#2B1020' stroke-width='1.6' fill='none' opacity='.5' d='M107 13V60M151 13V58M64 38H107'/><path fill='#2B1020' d='M112 39h10v2.6h-10z'/><path fill='#F2B632' d='M217 44Q226 47 227 53H214Z'/><g><circle cx='52' cy='67' r='18' fill='#2B1020'/><circle cx='52' cy='67' r='15' fill='#2B1020'/><circle cx='52' cy='67' r='8' fill='#F8F1F4'/><circle cx='52' cy='67' r='3' fill='#2B1020'/></g><g><circle cx='190' cy='67' r='18' fill='#2B1020'/><circle cx='190' cy='67' r='15' fill='#2B1020'/><circle cx='190' cy='67' r='8' fill='#F8F1F4'/><circle cx='190' cy='67' r='3' fill='#2B1020'/></g></svg>",
};
