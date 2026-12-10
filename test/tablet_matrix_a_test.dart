// Tablet sweep, group a (test/support/tablet_matrix.dart): every screen of the group opens without a layout
// error at every tablet size of the sweep and on two phones. This file also checks that the groups cover
// every screen of the shot harness.
import 'support/tablet_matrix.dart';

void main() {
  matrixCoverageTest();
  runMatrixGroup('a');
}
