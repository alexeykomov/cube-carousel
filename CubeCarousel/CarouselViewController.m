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
@property (assign, nonatomic) CGFloat startOffset;
@property (assign, nonatomic) NSUInteger startIndex;

@end

static NSString * const kSlideCellIdentifier = @"slideCellId";
static const CGFloat kEdgeAngle = M_PI_4;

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
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/15bac63e-a6ef-4ea7-9a94-4a1c1ee036cc/3c88fa11-07fb-4f32-9777-0827c76e5fa3.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/a9b2e0f0-ef25-451e-b544-7056dcc64e55/1c55cb77-3fa9-46ba-88d4-0a4a0ee51806_m.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/c1cb6789-7047-4453-8ac7-4facaf2528a7/18ccf2fa-000d-4259-8d7b-bbe107f23967.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/15bac63e-a6ef-4ea7-9a94-4a1c1ee036cc/3c88fa11-07fb-4f32-9777-0827c76e5fa3.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/a9b2e0f0-ef25-451e-b544-7056dcc64e55/1c55cb77-3fa9-46ba-88d4-0a4a0ee51806_m.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/c1cb6789-7047-4453-8ac7-4facaf2528a7/18ccf2fa-000d-4259-8d7b-bbe107f23967.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/15bac63e-a6ef-4ea7-9a94-4a1c1ee036cc/3c88fa11-07fb-4f32-9777-0827c76e5fa3.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/a9b2e0f0-ef25-451e-b544-7056dcc64e55/1c55cb77-3fa9-46ba-88d4-0a4a0ee51806_m.ism/manifest(format=m3u8-aapl)", width, height],
        [NSString stringWithFormat:@"https://mediasahqunotonehub01-uano1.streaming.media.azure.net/c1cb6789-7047-4453-8ac7-4facaf2528a7/18ccf2fa-000d-4259-8d7b-bbe107f23967.ism/manifest(format=m3u8-aapl)", width, height],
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
        [self.collectionView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.collectionView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.collectionView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
    ]];
    [self.collectionView reloadData];
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    CGFloat contentOffsetX = self.collectionView.contentOffset.x;
    self.startOffset = contentOffsetX;
    self.startIndex = [self getIndexOfScrolledItem];
    
    SlideCollectionViewCell *nextCell = [self getCellByIndex:self.startIndex + 1];
    if (nextCell != nil) {
        [nextCell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
        [nextCell.contentView.layer setTransform:[self getTransformForAngle:M_PI_4]];
    }
    SlideCollectionViewCell *prevCell = [self getCellByIndex:self.startIndex - 1];
    if (prevCell != nil) {
        [prevCell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
        [nextCell.contentView.layer setTransform:[self getTransformForAngle:-M_PI_4]];
    }
    
    NSLog(@"contentOffsetY: %f", contentOffsetX);
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat contentOffsetY = self.collectionView.contentOffset.x;
    CGFloat diff = contentOffsetY - self.startOffset;
    if (diff > 0) {
        
    }
    NSLog(@"Diff: %f", diff);
    CGFloat angle = [self calculateAngleForOffset:diff maxOffset:self.view.safeAreaLayoutGuide.layoutFrame.size.width];
    CGFloat angleInDegrees = angle * (180.0 / M_PI);
    NSLog(@"Angle: %f degrees", angleInDegrees);
    [self applyTransform:angle movingLeft:diff > 0];
}

- (void)applyTransform:(CGFloat)angle movingLeft:(BOOL)movingLeft{
    
    NSLog(@"Index: %lu", self.startIndex);
    SlideCollectionViewCell *cell = [self getCellByIndex:self.startIndex];

    CATransform3D rotationTransform;
    if (movingLeft) {
        [cell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
        rotationTransform = [self getTransformForAngle:-angle];
        SlideCollectionViewCell *nextCell = [self getCellByIndex:self.startIndex + 1];
        if (nextCell != nil) {
            [nextCell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
            [nextCell.contentView.layer setTransform:[self getTransformForAngle:M_PI_4 - angle]];
        }
    } else {
        [cell.contentView.layer setAnchorPoint:CGPointMake(0, 0.5)];
        rotationTransform = [self getTransformForAngle:angle];
        SlideCollectionViewCell *prevCell = [self getCellByIndex:self.startIndex - 1];
        if (prevCell != nil) {
            [prevCell.contentView.layer setAnchorPoint:CGPointMake(1, 0.5)];
            [prevCell.contentView.layer setTransform:[self getTransformForAngle:-M_PI_4 + angle]];
        }
    }
    
    [cell.contentView.layer setTransform:rotationTransform];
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

- (nonnull __kindof UICollectionViewCell *)collectionView:(nonnull UICollectionView *)collectionView
                                   cellForItemAtIndexPath:(nonnull NSIndexPath *)indexPath {
    SlideCollectionViewCell *cell =
    [self.collectionView dequeueReusableCellWithReuseIdentifier:kSlideCellIdentifier
                                                   forIndexPath:indexPath];
    NSString *imageURL = self.videoURLs[indexPath.row];
    [cell setUpWithVideoURL:imageURL];
    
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

- (CGFloat)calculateAngleForOffset:(CGFloat)offset maxOffset:(CGFloat)maxOffset {
    NSLog(@"offset: %f", offset);
    // Normalize the offset between 0 and the maximum offset
    CGFloat normalizedOffset = fabs(offset) / maxOffset;
    
    // Calculate the angle between 0 and pi/4 (45 degrees) based on the normalized offset
    CGFloat angle = normalizedOffset * (M_PI / 4.0);
    
    // Ensure the angle is within the valid range
    angle = fmax(0.0, fmin(angle, M_PI / 4.0));
    
    return angle;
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
