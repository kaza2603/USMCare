// import 'package:flutter/material.dart';

// import 'custom_elevated_button.dart';
// import 'rounded_icon_btn.dart';

// class RowButtonWidgets extends StatelessWidget {
//   const RowButtonWidgets({
//     super.key,
//     required this.btnText,
//     required this.roundedBtnFunction,
//     required this.elevatedButtonFCT,
//     required this.roundedBtnIcon,
//   });
//   final Function roundedBtnFunction;
//   final Function elevatedButtonFCT;
//   final IconData roundedBtnIcon;
//   final String btnText;
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       height: kBottomNavigationBarHeight + 10,
//       child: Container(
//         color: Theme.of(context).scaffoldBackgroundColor,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 5),
//           child: Row(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Expanded(
//                 flex: 1,
//                 child: RoundedIconButton(
//                   elevation: 2,
//                   function: () {
//                     roundedBtnFunction();
//                   },
//                   icon: roundedBtnIcon,
//                   isMini: false,
//                 ),
//               ),
//               const SizedBox(
//                 width: 10,
//               ),
//               Expanded(
//                 flex: 5,
//                 child: SizedBox(
//                   height: double.infinity,
//                   child: CustomElevatedButton(
//                     buttonText: btnText,
//                     fct: () {
//                      elevatedButtonFCT();
//                     },
//                     widthHeightpadding: const [8, 8],
//                     margin: 0,
//                     borderRadius: 12,
//                     elevation: 1,
//                     textColor: Colors.white,
//                     color: Theme.of(context).primaryColor,
//                   ),
//                 ),
//               ),
//               const SizedBox(
//                 width: 10,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
