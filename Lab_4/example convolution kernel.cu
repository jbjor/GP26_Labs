



__global__ void convolution_kernel(float* input, float* output, unsigned int width, unsigned int height) {


    int outRow = blockIdx.y*blockDim.y + threadIdx.y;   // Compute the row/column index of the output pixel
    int outCol = blockIdx.x*blockDim.x + threadIdx.x;   // that this thread will compute

    if (outRow < height && outCol < width) {  // Check if the thread is within the bounds of the output image
        float sum = 0.0f;  
        for(int filterRow = 0; filterRow < FILTER_DIM; ++filterRow) { // Loop over the rows of the filter
            for(int filterCol = 0; filterCol < FILTER_DIM; ++filterCol) { // Loop over the columns of the filter
                int inRow = outRow - FILTER_RADIUS + filterRow; // Compute the corresponding row/column index of the input pixel
                int inCol = outCol - FILTER_RADIUS + filterCol;
                if(inRow >= 0 && inRow < height && inCol >= 0 && inCol < width) {   
                    // Check if the input pixel is within the bounds of the input image
                    sum += filter_c[filterRow][filterCol]*input[inRow*width + inCol];   
                }                                           // Accumulate the product of the filter value and the input pixel value
            }       
        }
        output[outRow*width + outCol] = sum;    // Write the computed value to the output image
    }
}