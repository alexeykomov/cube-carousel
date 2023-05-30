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

- (void)prepareForReuse {
    [super prepareForReuse];
    [self.loadImageOperation cancel];
    [self.imageView setImage:nil];
    [self.contentView.layer setTransform:CATransform3DIdentity];
}

@end
