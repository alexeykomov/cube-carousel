//
//  CarouselViewController.m
//  CubeCarousel
//
//  Created by Alex K on 29.05.23.
//

#import "CarouselViewController.h"
#import "SlideCollectionViewCell.h"
#import <QuartzCore/QuartzCore.h>

@interface CarouselViewController ()

@property (strong, nonatomic) UICollectionView *collectionView;
@property (strong, nonatomic) NSArray *videoURLs;
@property (strong, nonatomic) NSArray *imageURLs;
@property (assign, nonatomic) CGFloat startOffset;
@property (assign, nonatomic) NSInteger startIndex;
@property (assign, nonatomic) BOOL dragging;

@end

static NSString * const kSlideCellIdentifier = @"slideCellId";
static const CGFloat kAngleBetweenEdges = M_PI_4;

@implementation CarouselViewController

- (void)viewWillLayoutSubviews {
  [super viewWillLayoutSubviews];
  self.collectionView.backgroundColor = [UIColor blackColor];
  self.collectionView.alwaysBounceHorizontal = YES;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.

    NSUInteger width = ((NSUInteger) floor(self.view.safeAreaLayoutGuide.layoutFrame.size.width));
    NSUInteger height = ((NSUInteger) floor(self.view.safeAreaLayoutGuide.layoutFrame.size.height));

    self.videoURLs = @[
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
        @"https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
    ];
    
    self.imageURLs = @[
        @"https://alexeykomovme.netlify.app/img/5c672bb3bb5e4795817f0024faf972e2.jpg",
        @"https://alexeykomovme.netlify.app/img/0d6032b8c2834263aca123b38416cac8.jpg",
        @"https://alexeykomovme.netlify.app/img/8ffd5eeffb554f30a2aa2203ff7355f9.jpg",
        @"https://alexeykomovme.netlify.app/img/9c048d1de80b448c8f9bdf5385899a52.jpg",
        @"https://alexeykomovme.netlify.app/img/49c5792460ac4910bce3dc5fddd487df.jpg",
        @"https://alexeykomovme.netlify.app/img/dd7639b7f7d34976b5d5bf04d5a66edc.jpg",
        @"https://alexeykomovme.netlify.app/img/830608cbe1f84504b43efe811c3c967d.jpg",
        @"https://alexeykomovme.netlify.app/img/31ae82bd92b448e1a778aad43b4efe14.jpg",
        @"https://alexeykomovme.netlify.app/img/ec34e41f3b834729ba0291353efe7845.jpg",
    ];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    [layout setScrollDirection:UICollectionViewScrollDirectionHorizontal];
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.showsHorizontalScrollIndicator = NO;
    [self.collectionView setPagingEnabled:YES];
    [self.collectionView registerClass:SlideCollectionViewCell.class forCellWithReuseIdentifier:kSlideCellIdentifier];
    self.collectionView.dataSource = self;
    self.collectionView.delegate = self;
    [self.view addSubview:self.collectionView];

    self.collectionView.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [self.collectionView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.collectionView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:0],
        [self.collectionView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:0],
        [self.collectionView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
    [self.collectionView reloadData];
}

#pragma mark - ScrollView
- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    CGFloat contentOffsetX = self.collectionView.contentOffset.x;
    NSLog(@"self.dragging = %@", self.dragging ? @"YES" : @"NO");
    self.startOffset = self.dragging ? self.startOffset : contentOffsetX;
    
    
    NSLog(@"scrollViewWillBeginDragging contentOffsetX: %f", contentOffsetX);
    
    if (!self.dragging) {
        self.startIndex =  [self getIndexOfScrolledItem];
    }
    
    NSLog(@"self.startIndex: %lu", self.startIndex);
    
    SlideCollectionViewCell *currentCell = [self getCellByIndex:self.startIndex];
    [currentCell pause];
    
    self.dragging = YES;
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat contentOffsetY = self.collectionView.contentOffset.x;
    CGFloat diff = contentOffsetY - self.startOffset;
    NSLog(@"diff: %f", diff);
    if (diff > 0) {
        
    }
    CGFloat angle = [self calculateAngleForOffset:diff maxOffset:self.view.safeAreaLayoutGuide.layoutFrame.size.width];
    
    [self applyTransform:angle movingLeft:diff > 0];
}

- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView withVelocity:(CGPoint)velocity targetContentOffset:(inout CGPoint *)targetContentOffset {
}

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    NSLog(@"scrollViewDidEndDecelerating dragging %d", scrollView.isTracking);
    
    self.dragging = scrollView.isTracking;
    NSUInteger indexToPlay = [self getIndexOfScrolledItem];
    NSLog(@"indexToPlay %lu", (unsigned long)indexToPlay);
    SlideCollectionViewCell *cell = [self getCellByIndex:[self getIndexOfScrolledItem]];
    [cell play];
}

#pragma mark - Collection view
- (nonnull __kindof UICollectionViewCell *)collectionView:(nonnull UICollectionView *)collectionView
                                   cellForItemAtIndexPath:(nonnull NSIndexPath *)indexPath {
    SlideCollectionViewCell *cell =
    [self.collectionView dequeueReusableCellWithReuseIdentifier:kSlideCellIdentifier
                                                   forIndexPath:indexPath];
    NSString *videoURL = self.videoURLs[indexPath.row];
    NSString *imageURL = self.imageURLs[indexPath.row];
    NSUInteger currentIndex = [self getIndexOfScrolledItem];
    [cell setUpWithVideoURL:videoURL imageURL:imageURL];
    if (currentIndex == indexPath.row && !self.dragging) {
        [cell play];
    }
    
    return cell;
}

- (NSInteger)collectionView:(nonnull UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return [self.videoURLs count];
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat width = self.view.frame.size.width;
    CGFloat height = self.view.frame.size.height;
    return CGSizeMake(width, height);
}

- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
    return 0.0;
}

# pragma mark - Transformations
- (CGFloat)calculateAngleForOffset:(CGFloat)offset maxOffset:(CGFloat)maxOffset {
    NSLog(@"offset: %f", offset);
    // Normalize the offset between 0 and the maximum offset.
    CGFloat normalizedOffset = fabs(offset) / maxOffset;
    
    // Calculate the angle between 0 and pi/4 (45 degrees) based on the normalized offset.
    CGFloat angle = normalizedOffset * (M_PI_4);
    
    // Ensure the angle is within the valid range.
//    angle = fmax(0.0, fmin(angle, M_PI_4));
    
    return angle;
}

- (void)applyTransform:(CGFloat)angle movingLeft:(BOOL)movingLeft {
    NSLog(@"Angle input: %.2f", [self radiansToDegrees:angle]);
    NSInteger index = self.startIndex;
    while (movingLeft && index < self.videoURLs.count) {
        SlideCollectionViewCell *nextCell = [self getCellByIndex:index];
        NSUInteger indexDiff = ABS(index - self.startIndex);
        if (nextCell == nil) {
            index++;
            continue;
        }
        CGFloat angleForIndex = indexDiff * M_PI_4 - angle;
        if (index == self.startIndex) {
            [nextCell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
            NSLog(@"Rotation Point %lu: (%.2f, %.2f)", index, nextCell.contentView.layer.anchorPoint.x, nextCell.contentView.layer.anchorPoint.y);
        } else {
            if (angleForIndex < 0) {
                [nextCell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
            } else {
                [nextCell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
            }
            
            NSLog(@"Rotation Point %lu: (%.2f, %.2f)", index, nextCell.contentView.layer.anchorPoint.x, nextCell.contentView.layer.anchorPoint.y);
        }
        
        NSLog(@"Angle in Degrees %lu : %.2f", index, [self radiansToDegrees:angleForIndex]);
        [nextCell.contentView.layer setTransform:[self getTransformForAngle:
                                                  angleForIndex]];
        index++;
    }
    
    index = self.startIndex;
    while (!movingLeft && index >= 0) {
        SlideCollectionViewCell *nextCell = [self getCellByIndex:index];
        NSUInteger indexDiff = ABS(index - self.startIndex);
        if (nextCell == nil) {
            index--;
            continue;
        }
        CGFloat angleForIndex = indexDiff * -M_PI_4 + angle;
        if (index == self.startIndex) {
            [nextCell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
            NSLog(@"Rotation Point %lu: (%.2f, %.2f)", index, nextCell.contentView.layer.anchorPoint.x, nextCell.contentView.layer.anchorPoint.y);
        } else {
            if (angleForIndex < 0) {
                [nextCell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
            } else {
                [nextCell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
            }
            
            NSLog(@"Rotation Point %lu: (%.2f, %.2f)", index, nextCell.contentView.layer.anchorPoint.x, nextCell.contentView.layer.anchorPoint.y);
        }
        
        NSLog(@"Angle in Degrees %lu : %.2f", index, [self radiansToDegrees:angleForIndex]);
        [nextCell.contentView.layer setTransform:[self getTransformForAngle:
                                                  angleForIndex]];
        index--;
    }
    //
//    if (!movingLeft && self.startIndex >= 0) {
//        SlideCollectionViewCell *cell = [self getCellByIndex:self.startIndex];
//        [cell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
//        CATransform3D rotationTransform = [self getTransformForAngle:angle];
//        [cell.contentView.layer setTransform:rotationTransform];
//    }
//    index = self.startIndex - 1;
//    while (!movingLeft && index >= 0) {
//        SlideCollectionViewCell *prevCell = [self getCellByIndex:index];
//        NSUInteger indexDiff = ABS(index - self.startIndex);
//        if (prevCell == nil) {
//            break;
//        }
//        [prevCell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
//        [prevCell.contentView.layer setTransform:[self getTransformForAngle:
//                                                  indexDiff * -M_PI_4 + angle]];
//        index--;
//    }
}

- (CATransform3D)getTransformForAngle:(CGFloat)angle {
    CATransform3D perspectiveTransform = CATransform3DIdentity;
    perspectiveTransform.m34 = -1.0 / 500.0; // Perspective effect
    CATransform3D rotationTransform = CATransform3DRotate(perspectiveTransform, angle, 0.0, 1.0, 0.0);
    return rotationTransform;
}

- (SlideCollectionViewCell *)getCellByIndex:(NSUInteger)index {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:index inSection:0];
    SlideCollectionViewCell *cell = (SlideCollectionViewCell *)[self.collectionView cellForItemAtIndexPath:indexPath];
    return cell;
}

- (NSUInteger)getIndexOfScrolledItem {
    NSUInteger indexOfScrolledItem = (NSUInteger) ABS(round(self.collectionView.contentOffset.x / self.view.frame.size.width));
    return indexOfScrolledItem;
}

- (CGFloat)radiansToDegrees:(CGFloat)radians {
    return radians * 180.0 / M_PI;
}
/*
 #pragma mark - Navigation

 // In a storyboard-based application, you will often want to do a little preparation before navigation
 - (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
 // Get the new view controller using [segue destinationViewController].
 // Pass the selected object to the new view controller.
 }
 */

@end
