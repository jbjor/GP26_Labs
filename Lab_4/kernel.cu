#include "support.h"

__constant__ float M_c[FILTER_SIZE][FILTER_SIZE];

__global__ void convolution(Matrix N, Matrix P) {   // input image N, output image P
  /********************************************************************
  Determine input and output indexes of each thread                       // to read from the input image and where to write to the output image
  Load a tile of the input image to shared memory
  Apply the filter on the input image tile
  Write the compute values to the output image at the correct indexes
  ********************************************************************/

  // INSERT KERNEL CODE HERE
  /********************************************************************
   *
   * Compute the convolution of input image N with filter M_c.
   * Each thread computes one output pixel in P.                          // so one thread has to do all the work to compute one output pixel, which is a sum of products of the filter and the input image tile
   *
   * Load the input image tile and its halo into shared memory.
   * Apply the filter to the shared-memory tile.
   * Write the result to the output image.
   *
   ********************************************************************/

  // The filter is stored in constant memory, so we don't need to load it or pass it separately through the funciton parameters.
  // The filter is already available to all threads in the kernel.

  // From support.h
  //#define FILTER_SIZE 5
  //#define TILE_SIZE 12      // this time the tile_size must be smaller than the block size, because we need to load the halo as well
  //#define BLOCK_SIZE (TILE_SIZE + FILTER_SIZE - 1)

  // so:
  //Filter radius becomes FILTER_SIZE / 2 = 2
  //Shared-memory tile: BLOCK_SIZE = 12 + 5 - 1 = 16
  //Halo: 2 pixels on every side    


  __shared__ float tile[BLOCK_SIZE][BLOCK_SIZE];   // actual 2 D shared-memory array w/ 256 floats
                                                   // only one needed this time, as the filter is already in constant memory

  int row = blockIdx.y * TILE_SIZE + threadIdx.y; // Compute the row of the *output* image P that this thread will compute
  int col = blockIdx.x * TILE_SIZE + threadIdx.x; // We are fetching the row/columns that is stored in a large 1D array in actual memory
                                                  // see matrix multiplication.txt

  // Cooperatively load the input tile, including the halo needed by the filter.
  int threadId = threadIdx.y * blockDim.x + threadIdx.x;  // Compute the thread's unique 1D ID within the block.
  int threadCount = blockDim.x * blockDim.y;  // blockDim.x and y = 16, which includes the halo
  int tileElementCount = BLOCK_SIZE * BLOCK_SIZE;

  for (int index = threadId; index < tileElementCount; index += threadCount) {  // why is threadcount used? Because we need to load the halo as well, so we need to load more than just the TILE_SIZE x TILE_SIZE elements
    int tileRow = index / BLOCK_SIZE;   // why is this used?  because we need to load the halo as well, so we need to load more than just the TILE_SIZE x TILE_SIZE elements
    int tileCol = index % BLOCK_SIZE;   // why is this used?  because we need to load the halo as well, so we need to load more than just the TILE_SIZE x TILE_SIZE elements

    int inputRow = blockIdx.y * TILE_SIZE + tileRow - FILTER_SIZE / 2; // Compute the row index of the input image N that corresponds to this tile element
    int inputCol = blockIdx.x * TILE_SIZE + tileCol - FILTER_SIZE / 2;

    if (inputRow >= 0 && inputRow < N.height && inputCol >= 0 && inputCol < N.width) {  // Check if the input pixel is within the bounds of the input image N
      tile[tileRow][tileCol] =
          N.elements[inputRow * N.pitch + inputCol];  // Load the input image pixel into shared memory tile
    } else {
      tile[tileRow][tileCol] = 0.0f;  // Handle out-of-bounds pixels by setting them to zero (zero-padding)
    }
  }

  __syncthreads();  // Synchronize threads to ensure all data is loaded into shared memory before proceeding

  // Apply the filter to this thread's output pixel.
  if (row < P.height && col < P.width) {
    float sum = 0.0f;

    for (int i = 0; i < FILTER_SIZE; ++i) {
      for (int j = 0; j < FILTER_SIZE; ++j) {
        sum += M_c[i][j] * tile[threadIdx.y + i][threadIdx.x + j];  // Access the filter from constant memory and the input tile from shared memory
      }
    }

    P.elements[row * P.pitch + col] = sum;  // Write the computed value to the output image P

  }
}