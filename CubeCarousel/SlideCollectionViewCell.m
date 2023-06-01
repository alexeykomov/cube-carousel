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
@property (nonatomic, strong) UIImageView *imageView;
@property (assign, nonatomic) BOOL playWhenReady;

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
    // self.playerLayer.frame = self.bounds;
}

- (void)setUpWithVideoURL:(NSString *)videoURL
                 imageURL:(NSString *)imageURL {
    NSURL *nsVideoURL = [NSURL URLWithString:videoURL];
    AVPlayerItem *playerItem = [AVPlayerItem playerItemWithURL:nsVideoURL];
    AVPlayer *player = [AVPlayer playerWithPlayerItem:playerItem];
    AVPlayerLayer *playerLayer = [AVPlayerLayer playerLayerWithPlayer:player];
    playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
    
    self.player = player;
    self.playerLayer = playerLayer;
    [self.contentView.layer addSublayer:self.playerLayer];
    self.playerLayer.frame = self.bounds;
    [self.player.currentItem addObserver:self forKeyPath:@"status" options:NSKeyValueObservingOptionNew context:nil];
    
    
    self.imageView = [[UIImageView alloc] init];
    [self.contentView addSubview:self.imageView];
    self.imageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.imageView.contentMode = UIViewContentModeScaleAspectFill;
    self.imageView.clipsToBounds = YES;
    self.imageView.backgroundColor = [UIColor blueColor];
    [NSLayoutConstraint activateConstraints:@[
        [self.imageView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [self.imageView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [self.imageView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [self.imageView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
    ]];
    
    [self setUpWithImageURL:imageURL];
}

- (void)setActive:(BOOL)active {
    _active = active;
    if (active) {
        //[self.player play];
        return;
    }
    //[self.player pause];
}

- (void)setUpWithImageURL:(NSString *)imageURL {
    __weak typeof(self) weakSelf = self;
    self.loadImageOperation = loadImage(imageURL, ^(UIImage *image, NSError *error) {
        __strong typeof(self) strongSelf = weakSelf;
        if (error || image == nil) {
            return;
        }
        [strongSelf.imageView setImage:image];
    });
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context {
    if (object == self.player.currentItem && [keyPath isEqualToString:@"status"]) {
        AVPlayerStatus status = self.player.status;
        if (status == AVPlayerStatusReadyToPlay && self.playWhenReady) {
            [self.player play];
            [self.imageView removeFromSuperview];
        } else if (status == AVPlayerStatusFailed) {
            NSLog(@"AVPlayer failed to load the video");
        }
    }
}

- (void)play {
    if (self.player.currentItem.status == AVPlayerLooperStatusReady) {
        [self.player play];
        [self.imageView setHidden:YES];
    }
    self.playWhenReady = YES;
}

- (void)pause {
    self.playWhenReady = NO;
    [self.player pause];
}

- (void)prepareForReuse {
    [super prepareForReuse];
    self.playWhenReady = NO;
    [self.loadImageOperation cancel];
    [self.imageView setImage:nil];
    [self.imageView removeFromSuperview];
    [self.contentView.layer setTransform:CATransform3DIdentity];
    [self.player.currentItem removeObserver:self forKeyPath:@"status" context:nil];
    [self.player pause];
    self.player = nil;
    [self.playerLayer removeFromSuperlayer];
    self.playerLayer = nil;
}

- (void)dealloc {
    [self.player.currentItem removeObserver:self forKeyPath:@"status" context:nil];
}

@end
