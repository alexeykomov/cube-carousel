//
//  SlideCollectionViewCell.m
//  CubeCarousel
//
//  Created by Alex K on 30.05.23.
//

#import "SlideCollectionViewCell.h"
#import "ImageUtils.h"

@interface SlideCollectionViewCell()

@property (strong, nonatomic) SDWebImageCombinedOperation *loadImageOperation;
@property (nonatomic, strong) AVPlayerLayer *playerLayer;

@end

@implementation SlideCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setUp];
    }
    return self;
}

- (void)setUp {
   
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.playerLayer.frame = self.bounds;
}

- (void)setUpWithVideoURL:(NSString *)videoURL {
    NSURL *nsVideoURL = [NSURL URLWithString:videoURL];
    AVPlayer *player = [AVPlayer playerWithURL:nsVideoURL];
    AVPlayerLayer *playerLayer = [AVPlayerLayer playerLayerWithPlayer:player];
    playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
    
    self.player = player;
    self.playerLayer = playerLayer;
    [self.contentView.layer addSublayer:playerLayer];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    [self.loadImageOperation cancel];
    [self.contentView.layer setTransform:CATransform3DIdentity];
    [self.player pause];
    self.player = nil;
    [self.playerLayer removeFromSuperlayer];
    self.playerLayer = nil;
}

@end
