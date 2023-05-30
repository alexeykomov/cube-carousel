//
//  ImageUtils.h
//  CubeCarousel
//
//  Created by Alex K on 30.05.23.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <SDWebImage/SDWebImage.h>

SDWebImageCombinedOperation* loadImage(NSString *url, void (^onImageReady)(UIImage *, NSError *));
