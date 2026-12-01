
__constant__ float M_c[FILTER_SIZE][FILTER_SIZE];

__global__ void convolution(Matrix N, Matrix P) {
  /********************************************************************
  Determine input and output indexes of each thread
  Load a tile of the input image to shared memory
  Apply the filter on the input image tile
  Write the compute values to the output image at the correct indexes
  ********************************************************************/

  // INSERT KERNEL CODE HERE
  /********************************************************************
   *
   * Compute the convolution of input image N with filter M_c.
   * Each thread computes one output pixel in P.
   *
   * Load the input image tile and its halo into shared memory.
   * Apply the filter to the shared-memory tile.
   * Write the result to the output image.
   *
   ********************************************************************/

  __shared__ float inputTile[BLOCK_SIZE][BLOCK_SIZE];

  int row = blockIdx.y * TILE_SIZE + threadIdx.y;
  int col = blockIdx.x * TILE_SIZE + threadIdx.x;

  // Cooperatively load the input tile, including the halo needed by the filter.
  int threadId = threadIdx.y * blockDim.x + threadIdx.x;
  int threadCount = blockDim.x * blockDim.y;
  int tileElementCount = BLOCK_SIZE * BLOCK_SIZE;

  for (int index = threadId; index < tileElementCount; index += threadCount) {
    int tileRow = index / BLOCK_SIZE;
    int tileCol = index % BLOCK_SIZE;

    int inputRow = blockIdx.y * TILE_SIZE + tileRow - FILTER_SIZE / 2;
    int inputCol = blockIdx.x * TILE_SIZE + tileCol - FILTER_SIZE / 2;

    if (inputRow >= 0 && inputRow < N.height &&
        inputCol >= 0 && inputCol < N.width) {
      inputTile[tileRow][tileCol] =
          N.elements[inputRow * N.pitch + inputCol];
    } else {
      inputTile[tileRow][tileCol] = 0.0f;
    }
  }

  __syncthreads();

  // Apply the filter to this thread's output pixel.
  if (row < P.height && col < P.width) {
    float sum = 0.0f;

    for (int i = 0; i < FILTER_SIZE; ++i) {
      for (int j = 0; j < FILTER_SIZE; ++j) {
        sum += M_c[i][j] *
               inputTile[threadIdx.y + i][threadIdx.x + j];
      }
    }

    P.elements[row * P.pitch + col] = sum;

  }
}