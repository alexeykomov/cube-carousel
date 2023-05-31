//
//  SlideCollectionViewCell.h
//  CubeCarousel
//
//  Created by Alex K on 30.05.23.
//

#import <UIKit/UIKit.h>
#import <AVKit/AVKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface SlideCollectionViewCell : UICollectionViewCell

@property (nonatomic, strong, nullable) AVPlayer *player;
@property (assign, nonatomic) BOOL active;
- (void)setUpWithVideoURL:(NSString *)videoURL
                 imageURL:(NSString *)imageURL;
- (void)play;
- (void)pause;

@end

NS_ASSUME_NONNULL_END
