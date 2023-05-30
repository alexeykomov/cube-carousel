//
//  ImageUtils.m
//  CubeCarousel
//
//  Created by Alex K on 30.05.23.
//

#import "ImageUtils.h"

#import "ImageUtils.h"
#import <UIKit/UIKit.h>

SDWebImageCombinedOperation* loadImage(NSString *url, void (^onImageReady)(UIImage *, NSError *)) {
  NSURL *urlForImage = [NSURL URLWithString:url];
  SDWebImageManager *manager = [SDWebImageManager sharedManager];
  return [manager loadImageWithURL:urlForImage options:0 progress:^(NSInteger receivedSize, NSInteger expectedSize, NSURL * _Nullable targetURL) {
  } completed:^(UIImage * _Nullable image, NSData * _Nullable data, NSError * _Nullable error, SDImageCacheType cacheType, BOOL finished, NSURL * _Nullable imageURL) {
    if (error) {
      onImageReady(nil, error);
    }
    if (image) {
      onImageReady(image, nil);
    }
  }];
}
