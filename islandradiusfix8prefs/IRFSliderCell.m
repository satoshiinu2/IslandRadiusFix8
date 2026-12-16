#import "IRFSliderCell.h"
#import <Preferences/PSSpecifier.h>

@interface IRFSliderCell ()
@property (nonatomic, strong) UILabel *irfTitleLabel;
@property (nonatomic, strong) UILabel *irfValueLabel;
@end

@implementation IRFSliderCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier specifier:(PSSpecifier *)specifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier specifier:specifier];
    if (self) {
        _irfTitleLabel = [[UILabel alloc] init];
        _irfTitleLabel.font = [UIFont systemFontOfSize:16.0];
        _irfTitleLabel.textColor = [UIColor labelColor];
        [self.contentView addSubview:_irfTitleLabel];

        _irfValueLabel = [[UILabel alloc] init];
        _irfValueLabel.font = [UIFont systemFontOfSize:16.0];
        _irfValueLabel.textColor = [UIColor secondaryLabelColor];
        _irfValueLabel.textAlignment = NSTextAlignmentRight;
        [self.contentView addSubview:_irfValueLabel];
    }
    return self;
}

- (void)refreshCellContentsWithSpecifier:(PSSpecifier *)specifier {
    [super refreshCellContentsWithSpecifier:specifier];
    self.irfTitleLabel.text = specifier.name;
    [self updateValueLabel];
}

- (void)controlChanged:(UIControl *)control {
    [super controlChanged:control];
    [self updateValueLabel];
}

- (void)updateValueLabel {
    UISlider *slider = (UISlider *)self.control;
    self.irfValueLabel.text = slider ? [NSString stringWithFormat:@"%.0f", slider.value] : nil;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = self.contentView.bounds.size.width;
    CGFloat margin = 16.0;
    CGFloat valueWidth = 56.0;
    self.irfTitleLabel.frame = CGRectMake(margin, 5.0, width - 2.0 * margin - valueWidth, 20.0);
    self.irfValueLabel.frame = CGRectMake(width - margin - valueWidth, 5.0, valueWidth, 20.0);
    self.control.frame = CGRectMake(margin, 32.0, width - 2.0 * margin, 30.0);
    // The stock title label is unused by this layout; keep it out of
    // the way in case a future iOS starts drawing it again.
    self.titleLabel.frame = CGRectZero;
}

@end
