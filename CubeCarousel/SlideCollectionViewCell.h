//
//  SlideCollectionViewCell.h
//  CubeCarousel
//
//  Created by Alex K on 30.05.23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SlideCollectionViewCell : UICollectionViewCell

@property (strong, nonatomic) UIImageView *imageView;
- (void)setUpWithImageURL:(NSString *)imageURL;

@end

NS_ASSUME_NONNULL_END
