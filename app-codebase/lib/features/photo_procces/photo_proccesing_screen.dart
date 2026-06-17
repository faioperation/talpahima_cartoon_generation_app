import 'dart:io';
import 'package:cartoon_app/app/constant/app_lottie.dart';
import 'package:cartoon_app/app/routes/route_name.dart';
import 'package:cartoon_app/data/models/api_response_models.dart';
import 'package:cartoon_app/data/services/api_service.dart';
import 'package:cartoon_app/features/components/alert_dialog_component.dart';
import 'package:cartoon_app/features/components/app_bar_without_title.dart';
import 'package:cartoon_app/features/components/common_background.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:sizer/sizer.dart';

class PhotoProccesingScreen extends StatefulWidget {
  final String imagePath;
  const PhotoProccesingScreen({super.key, required this.imagePath});

  @override
  State<PhotoProccesingScreen> createState() => _PhotoProccesingScreenState();
}

class _PhotoProccesingScreenState extends State<PhotoProccesingScreen> {
  bool imageLoading = true;
  bool isProcessing = true;
  String? errorMessage;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _uploadAndProcess();
  }

  Future<void> _uploadAndProcess() async {
    try {
      debugPrint('🚀 Starting upload for: ${widget.imagePath}');
      
      final UploadResponse response = await _apiService.uploadImage(widget.imagePath);
      
      if (response.success) {
        debugPrint('Upload successful!');
        debugPrint('Original ID: ${response.original.id}');
        debugPrint('Cartoon URL: ${response.cartoon.imageUrl}');
        
        if (mounted) {
          GoRouter.of(context).pushReplacementNamed(
            RouteName.photoResultScreen,
            extra: {
              "imagePath": widget.imagePath,
              "originalId": response.original.id,
              "originalUrl": response.original.imageUrl,
              "cartoonId": response.cartoon.id,
              "cartoonUrl": response.cartoon.imageUrl,
            },
          );
        }
      } else {
        throw Exception('Upload failed');
      }
    } catch (e) {
      debugPrint('❌ Upload error: $e');
      if (mounted) {
        setState(() {
          isProcessing = false;
          errorMessage = e.toString();
        });
        
        CustomAlertDialog.show(
          context: context,
          title: "Processing Failed",
          message: "Failed to generate cartoon. Please try again.\n\nError: $e",
          confirmText: "Go Back",
          showCancel: false,
          onConfirm: () {
            Navigator.of(context).pop();
          },
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBarWithoutTitle(),
      body: CommonBackground(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            children: [
              Spacer(),

              Stack(
                children: [
                  Center(
                    child: Image.file(
                      File(widget.imagePath),
                      height: 39.h,
                      width: 86.w,
                      fit: BoxFit.cover,
                      frameBuilder: (
                        BuildContext context,
                        Widget child,
                        int? frame,
                        bool wasSynchronouslyLoaded,
                      ) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          Future.delayed(Duration.zero, () {
                            if (mounted) {
                              setState(() => imageLoading = false);
                            }
                          });
                          return child;
                        } else {
                          return SizedBox(
                            height: 39.h,
                            width: 86.w,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  if (isProcessing)
                    Center(
                      child: Lottie.asset(
                        AppLottie.processLottie,
                        height: 39.5.h,
                        width: 93.w,
                      ),
                    ),
                ],
              ),

              SizedBox(height: 3.h),
              
              if (isProcessing)
                Text(
                  "Creating your cartoon...",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              
              if (errorMessage != null)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text(
                    errorMessage!,
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontSize: 12.sp,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
