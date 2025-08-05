x = 5; 
y = 10; 
z = x + y; % 15
disp(['z = ', num2str(z)])

row_vector = [1 2 3 4];
disp(['Row vector: ', mat2str(row_vector)])

column_vector = [1; 2; 3; 4];
disp('Column vector:')
disp(column_vector)

matrix = [1 2; 3 4];
disp('Matrix:')
disp(matrix)

row_vector_index_1 = row_vector(1);
disp(['row_vector(1) = ', num2str(row_vector_index_1)])

column_vector_index_2 = column_vector(2);
disp(['column_vector(2) = ', num2str(column_vector_index_2)])

matrix_row_1_column_2 = matrix(1, 2);
disp(['matrix(1,2) = ', num2str(matrix_row_1_column_2)])

total_row_vector_sum = sum(row_vector);
disp(['Sum of row vector = ', num2str(total_row_vector_sum)])

total_column_vector_sum = sum(column_vector);
disp(['Sum of column vector = ', num2str(total_column_vector_sum)])

average_of_row_vector = mean(row_vector);
disp(['Mean of row vector = ', num2str(average_of_row_vector)])

average_of_column_vector = mean(column_vector);
disp(['Mean of column vector = ', num2str(average_of_column_vector)])

row_vector_minimum_value = min(row_vector);
disp(['Min of row vector = ', num2str(row_vector_minimum_value)])

column_vector_maximum_value = max(column_vector);
disp(['Max of column vector = ', num2str(column_vector_maximum_value)])

number_of_elements_in_matrix = length(matrix);
disp(['Length of matrix = ', num2str(number_of_elements_in_matrix)])

matrix_size = size(matrix);
disp(['Size of matrix = ', mat2str(matrix_size)])
