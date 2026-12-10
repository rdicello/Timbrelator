import torch
import torch.nn as nn


class ConvBlock(nn.Module):

    def __init__(self, input_channels, output_channels):
        super().__init__()

        self.layer = nn.Sequential(
            nn.Conv2d(
                input_channels,
                output_channels,
                kernel_size=3,
                padding=1,
                bias=False
            ),
            nn.BatchNorm2d(output_channels),
            nn.GELU(),
            nn.MaxPool2d(2)
        )


    def forward(self, x):
        return self.layer(x)


class SynthCNN(nn.Module):

    def __init__(
        self,
        continuous_count,
        category_sizes
    ):
        super().__init__()


        self.encoder = nn.Sequential(
            ConvBlock(1, 32),
            ConvBlock(32, 64),
            ConvBlock(64, 128),
            ConvBlock(128, 256)
        )


        self.embedding = nn.Sequential(

            nn.AdaptiveAvgPool2d((4,4)),

            nn.Flatten(),

            nn.Linear(
                256 * 4 * 4,
                1024
            ),

            nn.GELU(),

            nn.Dropout(0.3)
        )


        # continuous outputs
        self.continuous_head = nn.Sequential(
            nn.Linear(
                1024,
                continuous_count
            ),
            nn.Sigmoid()
        )


        # categorical outputs
        self.category_heads = nn.ModuleList(
            [
                nn.Linear(1024, size)
                for size in category_sizes
            ]
        )


    def forward(self, x):

        x = self.encoder(x)

        x = self.embedding(x)


        continuous = self.continuous_head(x)


        categories = [
            head(x)
            for head in self.category_heads
        ]


        return continuous, categories

