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
@property (strong, nonatomic) NSArray *imageURLs;
@property (assign, nonatomic) CGFloat startOffset;

@end

static NSString * const kSlideCellIdentifier = @"slideCellId";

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

    self.imageURLs = @[
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/65/375/812.jpg?hmac=NYN8_3sNWrZYlUZdYfH7DitEOK4-5psPUzD2XKfcZr4", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/952/375/812.jpg?hmac=Xf27zGiNmPxEJGWm-JTZoKbKIH-8Z_1loIIh6blieJQ", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/319/375/812.jpg?hmac=ZhHeitCg8-rOie0FkyDz0p8TcEQDPNWeQKRFhzd5_2E", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/65/375/812.jpg?hmac=NYN8_3sNWrZYlUZdYfH7DitEOK4-5psPUzD2XKfcZr4", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/952/375/812.jpg?hmac=Xf27zGiNmPxEJGWm-JTZoKbKIH-8Z_1loIIh6blieJQ", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/319/375/812.jpg?hmac=ZhHeitCg8-rOie0FkyDz0p8TcEQDPNWeQKRFhzd5_2E", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/65/375/812.jpg?hmac=NYN8_3sNWrZYlUZdYfH7DitEOK4-5psPUzD2XKfcZr4", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/952/375/812.jpg?hmac=Xf27zGiNmPxEJGWm-JTZoKbKIH-8Z_1loIIh6blieJQ", width, height],
        [NSString stringWithFormat:@"https://fastly.picsum.photos/id/319/375/812.jpg?hmac=ZhHeitCg8-rOie0FkyDz0p8TcEQDPNWeQKRFhzd5_2E", width, height],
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
    CGFloat contentOffsetY = self.collectionView.contentOffset.y;
    self.startOffset = contentOffsetY;
    NSLog(@"contentOffsetY: %f", contentOffsetY);
    
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    CGFloat contentOffsetY = self.collectionView.contentOffset.x;
    CGFloat diff = contentOffsetY - self.startOffset;
    NSLog(@"Diff: %f", diff);
    CGFloat angle = [self calculateAngleForOffset:diff maxOffset:self.view.safeAreaLayoutGuide.layoutFrame.size.width];
    CGFloat angleInDegrees = angle * (180.0 / M_PI);
    NSLog(@"Angle: %f degrees", angleInDegrees);
    [self applyTransform:angle];
}

- (void)applyTransform:(CGFloat)angle {
    NSUInteger index = [self getIndexOfScrolledItem];
    NSLog(@"Index: %lu", index);
    SlideCollectionViewCell *cell = [self getCellByIndex:index];
    
    CATransform3D perspectiveTransform = CATransform3DIdentity;
    perspectiveTransform.m34 = -1.0 / 500.0; // Perspective effect

    CATransform3D rotationTransform = CATransform3DRotate(perspectiveTransform, angle, 0.0, 1.0, 0.0);
    NSLog(@"Rotation Transform Matrix: [%f, %f, %f, %f]\n[%f, %f, %f, %f]\n[%f, %f, %f, %f]\n[%f, %f, %f, %f]",
          rotationTransform.m11, rotationTransform.m12, rotationTransform.m13, rotationTransform.m14,
          rotationTransform.m21, rotationTransform.m22, rotationTransform.m23, rotationTransform.m24,
          rotationTransform.m31, rotationTransform.m32, rotationTransform.m33, rotationTransform.m34,
          rotationTransform.m41, rotationTransform.m42, rotationTransform.m43, rotationTransform.m44);

    [cell.contentView.layer setTransform:rotationTransform];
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
    NSString *imageURL = self.imageURLs[indexPath.row];
    [cell setUpWithImageURL:imageURL];
    
    return cell;
}

- (NSInteger)collectionView:(nonnull UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return [self.imageURLs count];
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
    // Normalize the offset between 0 and the maximum offset
    CGFloat normalizedOffset = offset / maxOffset;
    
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
