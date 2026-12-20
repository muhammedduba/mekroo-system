import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

class AppPaginationLayout extends StatefulWidget {
  final int totalCount;
  final int pageSize;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPageSizeChanged;
  final int initialPage;

  const AppPaginationLayout({
    super.key,
    required this.totalCount,
    required this.pageSize,
    required this.onPageChanged,
    required this.onPageSizeChanged,
    this.initialPage = 1,
  });

  @override
  AppPaginationLayoutState createState() => AppPaginationLayoutState();
}

class AppPaginationLayoutState extends State<AppPaginationLayout> {
  late int _currentPage;
  final int _maxPageButtons = 5;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
  }

  @override
  void didUpdateWidget(covariant AppPaginationLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPage != _currentPage) {
      _currentPage = widget.initialPage;
    }
  }

  int get _totalPages {
    if (widget.totalCount <= 0 || widget.pageSize <= 0) {
      return 1;
    }
    return (widget.totalCount / widget.pageSize).ceil();
  }

  void _goToPage(int page) {
    if (page < 1 || page > _totalPages) return;
    setState(() {
      _currentPage = page;
    });
    widget.onPageChanged(page);
  }

  void _goToPreviousPage() {
    _goToPage(_currentPage - 1);
  }

  void _goToNextPage() {
    _goToPage(_currentPage + 1);
  }

  List<Widget> _buildPageButtons() {
    List<Widget> buttons = [];
    int startPage = max(1, _currentPage - (_maxPageButtons ~/ 2));
    int endPage = min(_totalPages, startPage + _maxPageButtons - 1);

    if (endPage - startPage < _maxPageButtons - 1) {
      startPage = max(1, endPage - _maxPageButtons + 1);
    }

    if (startPage > 1) {
      buttons.add(const Text('...'));
    }
    buttons.addAll(
      List.generate(endPage - startPage + 1, (index) {
        final i = startPage + index;
        final isCurrent = i == _currentPage;
        return GestureDetector(
          onTap: () => _goToPage(i),
          child: Container(
            height: 30,
            width: 30,
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: isCurrent ? AppColors.primaryLight : AppColors.primaryLight.withValues(alpha: 0.2),
            ),
            child: Center(
              child: Text(
                i.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isCurrent ? Colors.white : AppColors.primaryLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      }),
    );

    if (endPage < _totalPages) {
      buttons.add(const Text('...'));
    }

    return buttons;
  }

  @override
  Widget build(BuildContext context) {
    final bool isFirstPage = _currentPage == 1;
    final bool isLastPage = _currentPage == _totalPages;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Text(AppStrings.rowsPerPage.tr, style: context.labelSmall),
                  DropdownMenu(
                    onSelected: (value) {
                      if (value == null) return;
                      widget.onPageSizeChanged(value);
                    },
                    textStyle: context.labelSmall,
                    width: 80,
                    initialSelection: widget.pageSize,
                    dropdownMenuEntries: const [
                      DropdownMenuEntry(value: 10, label: '10'),
                      DropdownMenuEntry(value: 20, label: '20'),
                      DropdownMenuEntry(value: 50, label: '50'),
                      DropdownMenuEntry(value: 100, label: '100'),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.first_page),
                onPressed: isFirstPage ? null : () => _goToPage(1),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: isFirstPage ? null : _goToPreviousPage,
              ),
              ..._buildPageButtons(),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: isLastPage ? null : _goToNextPage,
              ),
              IconButton(
                icon: const Icon(Icons.last_page),
                onPressed: isLastPage ? null : () => _goToPage(_totalPages),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
